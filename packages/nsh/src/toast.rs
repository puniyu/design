use crate::{
    Size, Variant, button,
    overlay::{panel, timed},
    paint,
    styles::{color::*, radius},
};
use nsh_core::prelude::*;
use std::rc::Rc;

use std::collections::VecDeque;
#[derive(Default, Clone, Copy, Debug, PartialEq, Eq)]
pub enum ToastType {
    #[default]
    Info,
    Success,
    Warning,
    Danger,
}
#[derive(Clone, Copy, Debug)]
pub struct ToastOptions {
    pub kind: ToastType,
    pub duration: u64,
}
impl Default for ToastOptions {
    fn default() -> Self {
        Self {
            kind: ToastType::Info,
            duration: 3000,
        }
    }
}

#[derive(Clone)]
struct Host {
    active: Signal<Option<Rc<Notice>>>,
    queue: Stored<VecDeque<Rc<Notice>>>,
    id: Rc<()>,
}
#[derive(PartialEq)]
struct Notice {
    message: String,
    kind: ToastType,
    duration: u64,
    sequence: u64,
}
#[derive(Clone, Default)]
struct Hosts {
    hosts: Vec<Host>,
    sequence: u64,
}

pub fn toast(message: impl Into<String>, options: ToastOptions) {
    let Some(hosts) = try_global::<Hosts>() else {
        return;
    };
    hosts.update(|state| {
        let Some(host) = state.hosts.last() else {
            return;
        };
        state.sequence += 1;
        let notice = Rc::new(Notice {
            message: message.into(),
            kind: options.kind,
            duration: options.duration,
            sequence: state.sequence,
        });
        if host.active.get_untracked().is_none() {
            host.active.set(Some(notice))
        } else {
            host.queue.with(|q| q.push_back(notice))
        }
    });
}

pub struct Toast;
pub fn toast_host() -> Toast {
    Toast
}
impl IntoElement for Toast {
    fn into_element(self) -> AnyElement {
        let hosts = global::<Hosts>();
        let active = signal(None);
        let queue = stored(VecDeque::new());
        let id = Rc::new(());
        hosts.update(|state| {
            state.hosts.push(Host {
                active,
                queue,
                id: id.clone(),
            })
        });
        cleanup(move || {
            if hosts.try_get().is_some() {
                hosts.update(|state| state.hosts.retain(|h| !Rc::ptr_eq(&h.id, &id)));
            }
        });
        dynamic(move || {
            active.get().map(|notice| {
                let sequence = notice.sequence;
                let close = move || {
                    if active
                        .get_untracked()
                        .is_some_and(|n| n.sequence == sequence)
                    {
                        active.set(queue.with(VecDeque::pop_front));
                    }
                };
                let (icon, bg, fg) = match notice.kind {
                    ToastType::Info => ("ⓘ", INFO_BACKGROUND, INFO_FOREGROUND),
                    ToastType::Success => ("✓", SUCCESS_BACKGROUND, SUCCESS_FOREGROUND),
                    ToastType::Warning => ("⚠", WARNING_BACKGROUND, WARNING_FOREGROUND),
                    ToastType::Danger => ("⊗", DANGER_BACKGROUND, DANGER_FOREGROUND),
                };
                let role = if notice.kind == ToastType::Danger {
                    AccessibilityRole::Alert
                } else {
                    AccessibilityRole::Status
                };
                let card = panel()
                    .rounded(px(radius::MD))
                    .bg(paint(bg))
                    .border_color(paint(bg))
                    .max_w(|| px((window().width.0 - 32.0).clamp(0.0, 420.0)))
                    .flex_row()
                    .items_center()
                    .gap(px(10.0))
                    .pl(px(16.0))
                    .pr(px(6.0))
                    .py(px(6.0))
                    .child(text(icon).text_color(paint(fg)).text_size(px(20.0)))
                    .child(
                        text(notice.message.clone())
                            .role(role)
                            .flex_shrink_1()
                            .text_color(paint(fg)),
                    )
                    .child(
                        button("×")
                            .aria_label("关闭提示")
                            .size(Size::Sm)
                            .variant(Variant::Ghost)
                            .on_press(close),
                    );
                overlay()
                    .top(px(16.0))
                    .left(px(16.0))
                    .right(px(16.0))
                    .items_center()
                    .child(timed(card, notice.duration, close))
            })
        })
    }
}
