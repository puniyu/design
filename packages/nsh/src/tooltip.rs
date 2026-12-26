use crate::{
    overlay::{anchor::trigger, panel},
    styles::radius,
};
use nsh_core::prelude::*;
use puniyu_styles::font;
use puniyu_styles::spacing;
use std::time::Duration;

pub struct Tooltip {
    label: String,
    content: String,
    press: Box<dyn Fn()>,
}
pub fn tooltip(label: impl Into<String>, content: impl Into<String>) -> Tooltip {
    Tooltip {
        label: label.into(),
        content: content.into(),
        press: Box::new(|| {}),
    }
}
impl Tooltip {
    pub fn on_press(mut self, f: impl Fn() + 'static) -> Self {
        self.press = Box::new(f);
        self
    }
}
impl IntoElement for Tooltip {
    fn into_element(self) -> AnyElement {
        let anchor = element_ref();
        let open = signal(false);
        let hover = signal(false);
        let focus = signal(false);
        let enter = move |_: &MouseEvent| {
            hover.set(true);
            open.set(true)
        };
        let leave = move |_: &MouseEvent| {
            hover.set(false);
            spawn(async move {
                timer(Duration::from_millis(150)).await;
                if hover.try_get() == Some(false) && focus.try_get() == Some(false) {
                    open.set(false)
                }
            });
        };
        view()
            .child(
                trigger(self.label, None)
                    .element_ref(&anchor)
                    .hint(self.content.clone())
                    .on_press(self.press)
                    .on_mouse_enter(enter)
                    .on_mouse_leave(leave)
                    .on_focus(move || {
                        focus.set(true);
                        open.set(true)
                    })
                    .on_blur(move || {
                        focus.set(false);
                        if !hover.get_untracked() {
                            open.set(false)
                        }
                    }),
            )
            .child(dynamic(move || {
                open.get().then(|| {
                    overlay()
                        .anchor(&anchor)
                        .placement(Placement::Top)
                        .offset(px(6.0))
                        .margin(px(spacing::SM))
                        .escape_only(true)
                        .on_cancel(move || open.set(false))
                        .child(
                            panel()
                                .max_w(|| {
                                    px((window().width.0 - 2.0 * spacing::SM).clamp(0.0, 280.0))
                                })
                                .rounded(px(radius::MD))
                                .px(px(10.0))
                                .py(px(6.0))
                                .on_mouse_enter(enter)
                                .on_mouse_leave(leave)
                                .child(
                                    text(self.content.clone()).text_size(px(font::CAPTION.size)),
                                ),
                        )
                })
            }))
            .into_element()
    }
}
