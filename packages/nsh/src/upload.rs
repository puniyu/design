use crate::i18n::{localized_button, t, tr};
use crate::{
    Size, Variant, paint,
    styles::{color::*, spacing},
};
use nsh_core::picker::{FilePickRequest, PickedFile, PickedStatus};
use nsh_core::{LiveRegion, prelude::*};
use std::rc::Rc;
use std::{cell::RefCell, pin::Pin};

type Request = Rc<dyn Fn(PickedFile) -> Pin<Box<dyn Future<Output = Result<(), String>>>>>;
pub struct Upload {
    request: Request,
    accept: String,
    multiple: bool,
    max_size: Option<u64>,
    disabled: Reactive<bool>,
}
pub fn upload<F: Future<Output = Result<(), String>> + 'static>(
    request: impl Fn(PickedFile) -> F + 'static,
) -> Upload {
    Upload {
        request: Rc::new(move |file| Box::pin(request(file))),
        accept: String::new(),
        multiple: false,
        max_size: None,
        disabled: false.into_reactive(),
    }
}
impl Upload {
    pub fn multiple(mut self, v: bool) -> Self {
        self.multiple = v;
        self
    }
    pub fn max_size(mut self, v: u64) -> Self {
        self.max_size = Some(v);
        self
    }
    pub fn accept(mut self, v: impl Into<String>) -> Self {
        self.accept = v.into();
        self
    }
    pub fn disabled(mut self, v: impl IntoReactive<bool>) -> Self {
        self.disabled = v.into_reactive();
        self
    }
}
fn accepts(rules: &str, file: &PickedFile) -> bool {
    let mime = file.mime.to_ascii_lowercase();
    let name = file.name.to_ascii_lowercase();
    rules
        .split(',')
        .map(str::trim)
        .filter(|s| !s.is_empty())
        .any(|rule| {
            if rule.starts_with('.') {
                name.ends_with(rule)
            } else if let Some(prefix) = rule.strip_suffix("/*") {
                mime.split_once('/').is_some_and(|(ty, _)| ty == prefix)
            } else {
                mime == rule
            }
        })
        || rules.trim().is_empty()
}
#[derive(Clone, PartialEq)]
enum Status {
    Pending,
    Running,
    Success,
    Failed(String),
    Cancelled,
}
#[derive(Clone, PartialEq)]
enum Problem {
    Format(String, String),
    Size(String, u64),
    Read(String),
}
impl Problem {
    fn message(&self) -> String {
        match self {
            Self::Format(name, accept) => {
                tr("upload.format", &[("name", name), ("accept", accept)])
            }
            Self::Size(name, size) => tr(
                "upload.size",
                &[("name", name), ("size", &size.to_string())],
            ),
            Self::Read(name) => tr("upload.read", &[("name", name)]),
        }
    }
}
impl IntoElement for Upload {
    fn into_element(self) -> AnyElement {
        let entries = signal(Vec::<(u64, PickedFile)>::new());
        let errors = signal(Vec::<Problem>::new());
        let next = signal(0u64);
        let busy = signal(0usize);
        let disabled = computed(move || self.disabled.get());
        let blocked = move || disabled.get() || (!self.multiple && busy.get() > 0);
        let mut picker = FilePickRequest::new(self.multiple, 0);
        if let Some(size) = self.max_size {
            picker = picker.max_size(size)
        }
        let accept = self.accept.to_ascii_lowercase();
        let choose = localized_button("upload.choose")
            .variant(Variant::Secondary)
            .disabled(blocked)
            .on_press(move || {
                if blocked() {
                    return;
                }
                let accept = accept.clone();
                let picker = picker.clone();
                spawn(async move {
                    let files = pick_files(picker).await;
                    if files.is_empty() || blocked() {
                        return;
                    }
                    let mut messages = Vec::new();
                    let mut selected = Vec::new();
                    for file in files {
                        if !accepts(&accept, &file) {
                            messages.push(Problem::Format(file.name.to_string(), accept.clone()))
                        } else if let Some(size) = self.max_size
                            && file.len > size
                        {
                            messages.push(Problem::Size(file.name.to_string(), size))
                        } else if file.status != PickedStatus::Read {
                            messages.push(Problem::Read(file.name.to_string()))
                        } else {
                            let id = next.get();
                            next.set(id + 1);
                            selected.push((id, file));
                            if !self.multiple {
                                break;
                            }
                        }
                    }
                    errors.set(messages);
                    if !selected.is_empty() {
                        entries.update(|items| {
                            if !self.multiple {
                                items.clear()
                            }
                            items.extend(selected)
                        })
                    }
                });
            });
        let rows = each(
            entries,
            |entry| entry.0,
            move |entry, _| {
                let (id, file) = entry.get_untracked();
                let name = file.name.clone();
                let status = signal(Status::Pending);
                let running = move || status.get() == Status::Running;
                let task = Rc::new(RefCell::new(None::<Spawned<()>>));
                let request = self.request.clone();
                let owner = Owner::current();
                let cancel = task.clone();
                let start = move || {
                    if disabled.get() || running() || status.get() == Status::Success {
                        return;
                    }
                    let work = request(file.clone());
                    status.set(Status::Running);
                    busy.update(|n| *n += 1);
                    let job = owner.run(|| {
                        spawn(async move {
                            let result = work.await;
                            busy.update(|n| *n -= 1);
                            status.set(match result {
                                Ok(()) => Status::Success,
                                Err(message) => Status::Failed(message),
                            })
                        })
                    });
                    task.replace(Some(job));
                };
                let name_for_upload = name.clone();
                let name_for_remove = name.clone();
                view()
                    .flex_row()
                    .flex_wrap()
                    .items_center()
                    .gap(px(spacing::SM))
                    .child(text(name).text_color(paint(FOREGROUND)))
                    .child(
                        text(move || match status.get() {
                            Status::Pending => t("upload.pending"),
                            Status::Running => t("upload.uploading"),
                            Status::Success => t("upload.success"),
                            Status::Failed(message) => {
                                tr("upload.failureDetail", &[("message", &message)])
                            }
                            Status::Cancelled => t("upload.cancelled"),
                        })
                        .text_color(move || {
                            paint(if matches!(status.get(), Status::Failed(_)) {
                                DANGER_FOREGROUND
                            } else {
                                FOREGROUND_SECONDARY
                            })
                        }),
                    )
                    .child(dynamic(move || {
                        let (label, action) = match status.get() {
                            Status::Success => return None,
                            Status::Failed(_) => ("common.retry", "upload.retryFile"),
                            _ => ("upload.upload", "upload.uploadFile"),
                        };
                        let name = name_for_upload.clone();
                        Some(
                            localized_button(label)
                                .reactive_aria_label(move || tr(action, &[("name", &name)]))
                                .size(Size::Sm)
                                .disabled(disabled)
                                .loading(running)
                                .on_press(start.clone()),
                        )
                    }))
                    .child(dynamic(move || {
                        let (label, action) = if running() {
                            ("common.cancel", "upload.cancelFile")
                        } else {
                            ("common.remove", "upload.removeFile")
                        };
                        let cancel = cancel.clone();
                        let name = name_for_remove.clone();
                        localized_button(label)
                            .reactive_aria_label(move || tr(action, &[("name", &name)]))
                            .size(Size::Sm)
                            .variant(Variant::Ghost)
                            .disabled(disabled)
                            .on_press(move || {
                                if running() {
                                    if let Some(job) = cancel.take() {
                                        job.cancel();
                                        busy.update(|n| *n -= 1);
                                        status.set(Status::Cancelled)
                                    }
                                } else {
                                    entries.update(|items| items.retain(|item| item.0 != id))
                                }
                            })
                    }))
            },
        );
        view()
            .gap(px(spacing::SM))
            .child(choose)
            .child(
                text(move || {
                    errors
                        .get()
                        .iter()
                        .map(Problem::message)
                        .collect::<Vec<_>>()
                        .join("\n")
                })
                .text_color(paint(DANGER_FOREGROUND))
                .accessibility_live_region(|| LiveRegion::Assertive),
            )
            .child(
                view()
                    .role(AccessibilityRole::Group)
                    .label(|| t("upload.selected"))
                    .gap(px(spacing::SM))
                    .accessibility_live_region(|| LiveRegion::Polite)
                    .child(rows),
            )
            .into_element()
    }
}
