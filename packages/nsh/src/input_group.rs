use crate::{
    Size, paint,
    styles::{color::*, font, radius, spacing},
};
use nsh_core::prelude::*;

pub struct InputGroup {
    label: String,
    value: Signal<String>,
    prepend: Option<AnyElement>,
    append: Option<AnyElement>,
    size: Size,
}

pub fn input_group(label: impl Into<String>, value: Signal<String>) -> InputGroup {
    InputGroup {
        label: label.into(),
        value,
        prepend: None,
        append: None,
        size: Size::Md,
    }
}

impl InputGroup {
    pub fn prepend(mut self, child: impl IntoElement) -> Self {
        self.prepend = Some(child.into_element());
        self
    }
    pub fn append(mut self, child: impl IntoElement) -> Self {
        self.append = Some(child.into_element());
        self
    }
    pub fn size(mut self, size: Size) -> Self {
        self.size = size;
        self
    }
}

impl IntoElement for InputGroup {
    fn into_element(self) -> AnyElement {
        let value = self.value;
        let focused = signal(false);
        let field = nsh_core::element::input()
            .label(self.label.clone())
            .value(value)
            .focusable(true)
            .flex_1()
            .h(px(self.size.height()))
            .text_size(px(font::LABEL_SIZE))
            .text_color(paint(FOREGROUND))
            .on_focus(move || focused.set(true))
            .on_blur(move || focused.set(false))
            .on_change(move |s: &str| value.set(s.to_owned()));
        view()
            .role(AccessibilityRole::Group)
            .label(self.label)
            .w_full()
            .flex_row()
            .items_center()
            .gap(px(spacing::SM))
            .px(px(spacing::MD))
            .rounded(px(radius::MD))
            .bg(paint(SURFACE))
            .ring_inset()
            .ring(px(1.))
            .ring_color(paint(BORDER_CONTROL))
            .hover(|s| s.ring_color(paint(FOREGROUND_SECONDARY)))
            .active(|s| s.ring(px(2.)))
            .outline(px(2.))
            .outline_offset(px(2.))
            .outline_color(move || {
                if focused.get() {
                    paint(FOCUS)
                } else {
                    AdaptiveColor::TRANSPARENT
                }
            })
            .children(self.prepend)
            .child(field)
            .children(self.append)
            .into_element()
    }
}
