use crate::{Size, Variant, button, paint, styles::color::*};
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
impl IntoElement for Upload {
    fn into_element(self) -> AnyElement {
        let entries = signal(Vec::<(u64, PickedFile)>::new());
        let errors = signal(String::new());
        let next = signal(0u64);
        let busy = signal(0usize);
        let disabled = computed(move || self.disabled.get());
        let blocked = move || disabled.get() || (!self.multiple && busy.get() > 0);
        let mut picker = FilePickRequest::new(self.multiple, 0);
        if let Some(size) = self.max_size {
            picker = picker.max_size(size)
        }
        let accept = self.accept.to_ascii_lowercase();
        let choose = button("选择文件")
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
                            messages.push(format!("{} 格式不支持，请选择 {}", file.name, accept))
                        } else if let Some(size) = self.max_size
                            && file.len > size
                        {
                            messages.push(format!(
                                "{} 过大，请选择不超过 {} 字节的文件",
                                file.name, size
                            ))
                        } else if file.status != PickedStatus::Read {
                            messages.push(format!("{} 无法读取", file.name))
                        } else {
                            let id = next.get();
                            next.set(id + 1);
                            selected.push((id, file));
                            if !self.multiple {
                                break;
                            }
                        }
                    }
                    errors.set(messages.join("\n"));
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
                    .gap(px(8.))
                    .child(text(name).text_color(paint(FOREGROUND)))
                    .child(
                        text(move || match status.get() {
                            Status::Pending => "待上传".to_string(),
                            Status::Running => "上传中".into(),
                            Status::Success => "上传成功".into(),
                            Status::Failed(message) => format!("上传失败 {message}"),
                            Status::Cancelled => "已取消".into(),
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
                        let label = match status.get() {
                            Status::Success => return None,
                            Status::Failed(_) => "重试",
                            _ => "上传",
                        };
                        Some(
                            button(label)
                                .aria_label(format!("{label} {name_for_upload}"))
                                .size(Size::Sm)
                                .disabled(disabled)
                                .loading(running)
                                .on_press(start.clone()),
                        )
                    }))
                    .child(dynamic(move || {
                        let label = if running() { "取消" } else { "移除" };
                        let cancel = cancel.clone();
                        button(label)
                            .aria_label(format!("{label} {name_for_remove}"))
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
            .gap(px(8.))
            .child(choose)
            .child(
                text(move || errors.get())
                    .text_color(paint(DANGER_FOREGROUND))
                    .accessibility_live_region(|| LiveRegion::Assertive),
            )
            .child(
                view()
                    .role(AccessibilityRole::Group)
                    .label("已选文件")
                    .gap(px(8.))
                    .accessibility_live_region(|| LiveRegion::Polite)
                    .child(rows),
            )
            .into_element()
    }
}
