use crate::{
    Size,
    overlay::{close_button, elevation, panel, timed},
    paint,
    styles::{color::*, shadow, spacing},
};
use nsh_core::prelude::*;

pub struct Notification {
    title: String,
    message: String,
    duration: u64,
    action: Option<Box<dyn Fn() -> AnyElement>>,
    close: Box<dyn Fn()>,
}
pub fn notification(title: impl Into<String>, message: impl Into<String>) -> Notification {
    Notification {
        title: title.into(),
        message: message.into(),
        duration: 0,
        action: None,
        close: Box::new(|| {}),
    }
}
impl Notification {
    pub fn duration(mut self, ms: u64) -> Self {
        self.duration = ms;
        self
    }
    pub fn action<E: IntoElement>(mut self, action: impl Fn() -> E + 'static) -> Self {
        self.action = Some(Box::new(move || action().into_element()));
        self
    }
    pub fn on_close(mut self, f: impl Fn() + 'static) -> Self {
        self.close = Box::new(f);
        self
    }
}
impl IntoElement for Notification {
    fn into_element(self) -> AnyElement {
        let closed = signal(false);
        let callback = stored(self.close);
        let close = move || {
            if !closed.get_untracked() {
                closed.set(true);
                callback.with(|f| f());
            }
        };
        dynamic(move || {
            (!closed.get()).then(|| {
                let mut body = view().flex_1().gap(px(spacing::MD)).child(
                    view()
                        .role(AccessibilityRole::Status)
                        .label(format!("{} {}", self.title, self.message))
                        .gap(px(spacing::XS))
                        .child(text(self.title.clone()).font_weight(FontWeight::SEMIBOLD))
                        .child(text(self.message.clone()).text_color(paint(FOREGROUND_SECONDARY))),
                );
                if let Some(action) = &self.action {
                    body = body.child(action());
                }
                let card = panel()
                    .shadow(elevation(shadow::LG))
                    .w(px(360.0))
                    .max_w_full()
                    .p(px(spacing::LG))
                    .gap(px(spacing::MD))
                    .flex_row()
                    .items_start()
                    .child(body)
                    .child(close_button(Size::Lg, "overlay.closeNotification").on_press(close));
                timed(card, self.duration, close)
            })
        })
    }
}
