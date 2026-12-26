use super::{Variant, button, paint};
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
            actions = actions.child(dynamic(move || {
                button(if expanded.get() { "收起" } else { "展开" })
                    .variant(Variant::Ghost)
                    .on_press(move || expanded.set(!expanded.get()))
            }));
            label
                .number_of_lines(move || if expanded.get() { 0 } else { self.lines })
                .text_overflow(nsh_core::EllipsizeMode::Tail)
        } else {
            label
        };
        if self.copyable {
            let feedback = signal("");
            actions = actions
                .child(button("复制").variant(Variant::Ghost).on_press(move || {
                    if feedback.get() == "复制中" {
                        return;
                    }
                    feedback.set("复制中");
                    let answer = set_clipboard_text(self.value.clone());
                    spawn(async move {
                        feedback.set(match answer.await {
                            ClipboardWrite::Written => "已复制",
                            ClipboardWrite::Failed => "复制失败",
                            _ => "已请求复制",
                        });
                    });
                }))
                .child(dynamic(move || {
                    text(feedback.get())
                        .role(AccessibilityRole::Status)
                        .text_color(paint(FOREGROUND))
                }));
        }
        view()
            .max_w_full()
            .child(label)
            .child(actions)
            .into_element()
    }
}
