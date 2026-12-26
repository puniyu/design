use crate::{Size, styles::color::FOREGROUND};
use nsh_core::{
    canvas::{LineCap, LineJoin},
    prelude::*,
};

pub struct Icon {
    path: String,
    label: String,
    size: Size,
}

pub fn icon(name: &str) -> Icon {
    Icon {
        path: match name {
            "plus" => "M4 12H20M12 4V20",
            "arrow" => "M4 12H20M13 5L20 12L13 19",
            "external" => "M9 5H4V20H19V15M10 14L20 4M12 4H20V12",
            _ => "M4 12L10 18L20 6",
        }
        .into(),
        label: String::new(),
        size: Size::Md,
    }
}

impl Icon {
    pub fn path(mut self, path: impl Into<String>) -> Self {
        self.path = path.into();
        self
    }
    pub fn label(mut self, label: impl Into<String>) -> Self {
        self.label = label.into();
        self
    }
    pub fn size(mut self, size: Size) -> Self {
        self.size = size;
        self
    }
}

impl IntoElement for Icon {
    fn into_element(self) -> AnyElement {
        let width = self.size.icon();
        let image = canvas(move || {
            Painter::new()
                .scale(width / 24., width / 24.)
                .stroke_color(rgb(if dark() {
                    FOREGROUND.dark
                } else {
                    FOREGROUND.light
                }))
                .line_cap(LineCap::Round)
                .line_join(LineJoin::Round)
                .line_width(2.)
                .stroke_svg(&self.path)
        })
        .w(px(width))
        .h(px(width))
        .flex_shrink_0();
        if self.label.trim().is_empty() {
            image.accessible(false).into_element()
        } else {
            image
                .role(AccessibilityRole::Image)
                .label(self.label)
                .into_element()
        }
    }
}
