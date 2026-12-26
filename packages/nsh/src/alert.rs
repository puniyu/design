use crate::{FeedbackStatus, paint, theme::body};
use nsh_core::prelude::*;
use puniyu_styles::icon;
use puniyu_styles::radius;
use puniyu_styles::spacing;
pub struct Alert {
    message: String,
    status: FeedbackStatus,
}
pub fn alert(message: impl Into<String>) -> Alert {
    Alert {
        message: message.into(),
        status: FeedbackStatus::Info,
    }
}
impl Alert {
    pub fn status(mut self, status: FeedbackStatus) -> Self {
        self.status = status;
        self
    }
}
impl IntoElement for Alert {
    fn into_element(self) -> AnyElement {
        let (bg, fg) = self.status.colors();
        body()
            .role(if self.status == FeedbackStatus::Danger {
                AccessibilityRole::Alert
            } else {
                AccessibilityRole::Status
            })
            .flex_row()
            .items_start()
            .gap(px(spacing::SM))
            .px(px(spacing::LG))
            .py(px(spacing::MD))
            .rounded(px(radius::MD))
            .bg(paint(bg))
            .child(self.status.icon(icon::MD))
            .child(text(self.message).flex_shrink_1().text_color(paint(fg)))
            .into_element()
    }
}
