use super::{Variant, paint};
use crate::button::reactive_button;
use crate::i18n::{localized_button, t};
use nsh_core::prelude::*;
use puniyu_styles::color::*;
use puniyu_styles::font;

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum TextVariant {
    Body,
    Compact,
    Control,
    Caption,
    Code,
}

pub struct PText {
    value: String,
    variant: TextVariant,
    lines: u32,
    copyable: bool,
}
pub fn p_text(value: impl Into<String>) -> PText {
    PText {
        value: value.into(),
        variant: TextVariant::Body,
        lines: 0,
        copyable: false,
    }
}
impl PText {
    pub fn variant(mut self, variant: TextVariant) -> Self {
        self.variant = variant;
        self
    }
    pub fn lines(mut self, lines: u32) -> Self {
        self.lines = lines;
        self
    }
    pub fn copyable(mut self, copyable: bool) -> Self {
        self.copyable = copyable;
        self
    }
}
impl IntoElement for PText {
    fn into_element(self) -> AnyElement {
        use TextVariant::*;
        let style = match self.variant {
            Body => font::BODY,
            Compact => font::COMPACT,
            Control => font::LABEL,
            Caption => font::CAPTION,
            Code => font::CODE,
        };
        let label = text(self.value.clone())
            .selectable(true)
            .text_size(px(style.size))
            .line_height(px(style.size * style.line_height))
            .font_family(style.family)
            .font_weight(if self.variant == Control {
                FontWeight::MEDIUM
            } else {
                FontWeight::NORMAL
            })
            .text_color(paint(if self.variant == Caption {
                FOREGROUND_SECONDARY
            } else {
                FOREGROUND
            }));
        if self.lines == 0 && !self.copyable {
            return label.into_element();
        }
        let expanded = signal(false);
        let mut actions = view().flex_row().flex_wrap();
        let label = if self.lines > 0 {
            actions = actions.child(
                reactive_button(
                    (move || {
                        t(if expanded.get() {
                            "common.collapse"
                        } else {
                            "common.expand"
                        })
                    })
                    .into_reactive(),
                )
                .variant(Variant::Ghost)
                .on_press(move || expanded.set(!expanded.get())),
            );
            label
                .number_of_lines(move || if expanded.get() { 0 } else { self.lines })
                .text_overflow(nsh_core::EllipsizeMode::Tail)
        } else {
            label
        };
        if self.copyable {
            let feedback = signal("");
            actions = actions
                .child(
                    localized_button("common.copy")
                        .variant(Variant::Ghost)
                        .on_press(move || {
                            if feedback.get() == "display.copying" {
                                return;
                            }
                            feedback.set("display.copying");
                            let answer = set_clipboard_text(self.value.clone());
                            spawn(async move {
                                feedback.set(match answer.await {
                                    ClipboardWrite::Written => "common.copied",
                                    ClipboardWrite::Failed => "common.copyFailed",
                                    _ => "display.copyRequested",
                                });
                            });
                        }),
                )
                .child(
                    text(move || match feedback.get() {
                        "" => String::new(),
                        key => t(key),
                    })
                    .role(AccessibilityRole::Status)
                    .text_color(paint(FOREGROUND)),
                );
        }
        view()
            .max_w_full()
            .child(label)
            .child(actions)
            .into_element()
    }
}
