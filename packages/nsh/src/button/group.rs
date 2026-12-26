use nsh_core::prelude::*;
use puniyu_styles::spacing;

pub struct ButtonGroup {
    label: String,
    buttons: Vec<crate::Button>,
}
pub fn button_group(
    label: impl Into<String>,
    buttons: impl IntoIterator<Item = crate::Button>,
) -> ButtonGroup {
    ButtonGroup {
        label: label.into(),
        buttons: buttons.into_iter().collect(),
    }
}
impl IntoElement for ButtonGroup {
    fn into_element(self) -> AnyElement {
        view()
            .role(AccessibilityRole::Group)
            .label(self.label)
            .max_w_full()
            .flex_row()
            .flex_wrap()
            .gap(px(spacing::XS))
            .children(self.buttons)
            .into_element()
    }
}
