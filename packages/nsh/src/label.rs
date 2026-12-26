use super::paint;
use nsh_core::prelude::*;
use puniyu_styles::color::*;
use puniyu_styles::font;

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum LabelVariant {
    Neutral,
    Accent,
    Info,
    Success,
    Warning,
    Danger,
}

pub struct Label {
    text: String,
    variant: LabelVariant,
    frame: fn(View, Text) -> AnyElement,
}

impl Label {
    pub(crate) fn new(
        text: String,
        variant: LabelVariant,
        frame: fn(View, Text) -> AnyElement,
    ) -> Self {
        Self {
            text,
            variant,
            frame,
        }
    }

    pub fn variant(mut self, variant: LabelVariant) -> Self {
        self.variant = variant;
        self
    }
}
impl IntoElement for Label {
    fn into_element(self) -> AnyElement {
        let (bg, fg) = match self.variant {
            LabelVariant::Neutral => (SURFACE_MUTED, FOREGROUND_SECONDARY),
            LabelVariant::Accent => (ACCENT_BACKGROUND, ACCENT_FOREGROUND),
            LabelVariant::Info => (INFO_BACKGROUND, INFO_FOREGROUND),
            LabelVariant::Success => (SUCCESS_BACKGROUND, SUCCESS_FOREGROUND),
            LabelVariant::Warning => (WARNING_BACKGROUND, WARNING_FOREGROUND),
            LabelVariant::Danger => (DANGER_BACKGROUND, DANGER_FOREGROUND),
        };
        let frame = view().max_w_full().bg(paint(bg));
        let label = text(self.text)
            .text_size(px(font::SMALL_LABEL.size))
            .font_weight(FontWeight::MEDIUM)
            .line_height(px(font::SMALL_LABEL.size * font::SMALL_LABEL.line_height))
            .text_color(paint(fg));
        (self.frame)(frame, label)
    }
}
