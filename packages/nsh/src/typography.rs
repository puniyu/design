use super::paint;
use nsh_core::prelude::*;
use puniyu_styles::color::FOREGROUND;
use puniyu_styles::font;

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum TypographyVariant {
    Body,
    Reading,
    Display,
    H1,
    H2,
    H3,
    H4,
}

pub struct Typography {
    value: String,
    variant: TypographyVariant,
}

pub fn typography(value: impl Into<String>) -> Typography {
    Typography {
        value: value.into(),
        variant: TypographyVariant::Body,
    }
}
impl Typography {
    pub fn variant(mut self, variant: TypographyVariant) -> Self {
        self.variant = variant;
        self
    }
}
impl IntoElement for Typography {
    fn into_element(self) -> AnyElement {
        use TypographyVariant::*;
        let (style, level) = match self.variant {
            Body => (font::BODY, 0u32),
            Reading => (font::READING, 0),
            Display => (font::DISPLAY, 1),
            H1 => (font::TITLE, 1),
            H2 => (font::PAGE, 2),
            H3 => (font::SECTION, 3),
            H4 => (font::COMPONENT, 4),
        };
        let latin = self.value.is_ascii();
        let label = text(self.value)
            .selectable(true)
            .text_size(px(style.size))
            .line_height(px(style.size * style.line_height))
            .text_color(paint(FOREGROUND));
        if level == 0 {
            return label.font_family(style.family).into_element();
        }
        label
            .role(AccessibilityRole::Header)
            .accessibility_level(level)
            .font_family(style.family)
            .font_weight(FontWeight::SEMIBOLD)
            .letter_spacing(px(if latin {
                style.size * style.tracking_em
            } else {
                0.
            }))
            .into_element()
    }
}
