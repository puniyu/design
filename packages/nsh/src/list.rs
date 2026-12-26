use crate::i18n::t;
use crate::paint;
use crate::{divider, theme::body};
use nsh_core::prelude::*;
use puniyu_styles::color::FOREGROUND_SECONDARY;
use puniyu_styles::spacing;

pub struct DisplayList {
    items: Vec<AnyElement>,
    empty: Option<AnyElement>,
}
pub fn list() -> DisplayList {
    DisplayList {
        items: vec![],
        empty: None,
    }
}
impl DisplayList {
    pub fn item(mut self, value: impl IntoElement) -> Self {
        self.items.push(value.into_element());
        self
    }
    pub fn empty(mut self, value: impl IntoElement) -> Self {
        self.empty = Some(value.into_element());
        self
    }
}
impl IntoElement for DisplayList {
    fn into_element(self) -> AnyElement {
        if self.items.is_empty() {
            return body()
                .items_center()
                .text_color(paint(FOREGROUND_SECONDARY))
                .child(
                    self.empty
                        .unwrap_or_else(|| text(|| t("common.empty")).into_element()),
                )
                .into_element();
        }
        let mut frame = body().role(AccessibilityRole::List);
        for (i, item) in self.items.into_iter().enumerate() {
            if i > 0 {
                frame = frame.child(divider());
            }
            frame = frame.child(view().py(px(spacing::MD)).child(item));
        }
        frame.into_element()
    }
}
