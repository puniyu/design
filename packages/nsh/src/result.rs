use crate::{
    FeedbackStatus,
    feedback::{centered, with_actions},
    paint,
};
use nsh_core::prelude::*;
use puniyu_styles::color::FOREGROUND;
use puniyu_styles::font;
use puniyu_styles::spacing;
pub struct ResultPanel {
    status: FeedbackStatus,
    title: String,
    message: Option<String>,
    actions: Vec<AnyElement>,
}
pub fn result(title: impl Into<String>) -> ResultPanel {
    ResultPanel {
        status: FeedbackStatus::Info,
        title: title.into(),
        message: None,
        actions: vec![],
    }
}
impl ResultPanel {
    pub fn status(mut self, status: FeedbackStatus) -> Self {
        self.status = status;
        self
    }
    pub fn message(mut self, message: impl Into<String>) -> Self {
        self.message = Some(message.into());
        self
    }
    pub fn action(mut self, action: impl IntoElement) -> Self {
        self.actions.push(action.into_element());
        self
    }
}
impl IntoElement for ResultPanel {
    fn into_element(self) -> AnyElement {
        let mut status = view()
            .items_center()
            .role(AccessibilityRole::Status)
            .child(self.status.icon(48.))
            .child(
                text(self.title)
                    .role(AccessibilityRole::Header)
                    .mt(px(spacing::MD))
                    .mb(px(spacing::XS))
                    .text_color(paint(FOREGROUND))
                    .text_size(px(font::SECTION.size))
                    .line_height(px(font::SECTION.size * font::SECTION.line_height))
                    .font_weight(FontWeight::SEMIBOLD)
                    .text_center(),
            );
        if let Some(message) = self.message {
            status = status.child(text(message).text_center());
        }
        with_actions(centered().child(status), self.actions, spacing::LG).into_element()
    }
}
