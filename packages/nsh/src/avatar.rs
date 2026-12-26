use crate::{Size, paint};
use nsh_core::{element::ImageSrc, prelude::*};
use puniyu_styles::{color::*, font, size};

pub struct Avatar {
    alt: String,
    src: Option<ImageSrc>,
    fallback: Option<AnyElement>,
    width: f32,
}
pub fn avatar(alt: impl Into<String>) -> Avatar {
    Avatar {
        alt: alt.into(),
        src: None,
        fallback: None,
        width: size::MD,
    }
}
impl Avatar {
    pub fn size(mut self, size: Size) -> Self {
        self.width = size.base();
        self
    }
    pub fn diameter(mut self, width: f32) -> Self {
        self.width = width;
        self
    }
    pub fn src(mut self, src: impl Into<ImageSrc>) -> Self {
        self.src = Some(src.into());
        self
    }
    pub fn text(self, value: impl Into<String>) -> Self {
        self.fallback(text(value.into()))
    }
    pub fn fallback(mut self, content: impl IntoElement) -> Self {
        self.fallback = Some(content.into_element());
        self
    }
}
impl IntoElement for Avatar {
    fn into_element(self) -> AnyElement {
        let mut frame = view()
            .items_center()
            .justify_center()
            .self_center()
            .flex_shrink_0()
            .w(px(self.width))
            .h(px(self.width))
            .rounded_full()
            .overflow_hidden()
            .bg(paint(ACCENT_BACKGROUND))
            .text_color(paint(ACCENT_FOREGROUND))
            .font_weight(FontWeight::SEMIBOLD)
            .text_size(px(font::LABEL.size))
            .line_height(px(font::LABEL.size));
        let fallback = self
            .fallback
            .unwrap_or_else(|| text(self.alt.chars().take(1).collect::<String>()).into_element());
        if !self.alt.is_empty() {
            frame = frame.role(AccessibilityRole::Image).label(self.alt);
        }
        if let Some(src) = self.src.filter(|src| !src.is_empty()) {
            let failed = signal(false);
            frame = frame
                .child(
                    view()
                        .absolute()
                        .opacity(move || if failed.get() { 1.0_f32 } else { 0.0 })
                        .child(fallback),
                )
                .child(when(
                    move || !failed.get(),
                    move || {
                        nsh_core::prelude::image(src.clone())
                            .object_fit(ResizeMode::Cover)
                            .w_full()
                            .h_full()
                            .on_error(move |_: &str| failed.set(true))
                    },
                ));
        } else {
            frame = frame.child(fallback);
        }
        frame.into_element()
    }
}
