use crate::paint;
use crate::theme::body;
use nsh_core::prelude::*;
use puniyu_styles::color::FOREGROUND_SECONDARY;
use puniyu_styles::spacing;

pub struct Descriptions(Vec<(String, AnyElement)>);
pub fn descriptions() -> Descriptions {
    Descriptions(vec![])
}
impl Descriptions {
    pub fn item(mut self, label: impl Into<String>, value: impl IntoElement) -> Self {
        self.0.push((label.into(), value.into_element()));
        self
    }
}
impl IntoElement for Descriptions {
    fn into_element(self) -> AnyElement {
        let mut frame = body().w_full();
        for (label, value) in self.0 {
            frame = frame.child(
                view()
                    .role(AccessibilityRole::Group)
                    .flex_row()
                    .gap(px(spacing::MD))
                    .py(px(spacing::SM))
                    .child(text(label).flex_1().text_color(paint(FOREGROUND_SECONDARY)))
                    .child(view().flex_1().flex_grow(2.).child(value)),
            );
        }
        frame.into_element()
    }
}
