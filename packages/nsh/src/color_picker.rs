use crate::{
    Size,
    i18n::tr,
    input,
    input::field_options,
    paint,
    styles::{color::*, radius, spacing},
};
use nsh_core::prelude::*;

pub struct ColorPicker {
    value: Signal<String>,
    label: String,
    size: Size,
    disabled: Reactive<bool>,
}
pub fn color_picker(value: Signal<String>) -> ColorPicker {
    ColorPicker {
        value,
        label: String::new(),
        size: Size::Md,
        disabled: false.into_reactive(),
    }
}
impl ColorPicker {
    field_options!();
}
impl IntoElement for ColorPicker {
    fn into_element(self) -> AnyElement {
        let disabled = computed(move || self.disabled.get());
        let value = self.value;
        let draft = signal(value.get_untracked());
        effect(move || draft.set(value.get()));
        let field = input(draft)
            .label(self.label)
            .localized_label("color.label");
        let name = field.label_text();
        let color = |s: &str| {
            s.strip_prefix('#')
                .filter(|s| s.len() == 6 && s.bytes().all(|b| b.is_ascii_hexdigit()))
                .and_then(|s| u32::from_str_radix(s, 16).ok())
        };
        let commit = move || draft.set(value.get());
        view()
            .flex_row()
            .items_center()
            .gap(px(spacing::SM))
            .child(
                view()
                    .role(AccessibilityRole::Button)
                    .label(move || tr("color.screen", &[("name", &name())]))
                    .focusable(move || !disabled.get())
                    .disabled(disabled)
                    .w(move || px(self.size.height()))
                    .h(move || px(self.size.height()))
                    .rounded(px(radius::MD))
                    .ring(px(1.))
                    .ring_color(paint(BORDER_CONTROL))
                    .hover(move |s| {
                        s.ring_color(move || {
                            paint(if disabled.get() {
                                BORDER_CONTROL
                            } else {
                                FOREGROUND_SECONDARY
                            })
                        })
                    })
                    .active(move |s| s.ring(move || px(if disabled.get() { 1. } else { 2. })))
                    .bg(move || {
                        let rgb = color(&value.get()).unwrap_or_default();
                        AdaptiveColor::rgb(rgb, rgb)
                    })
                    .focus_visible(|s| {
                        s.outline(px(2.))
                            .outline_offset(px(2.))
                            .outline_color(paint(FOCUS))
                    })
                    .on_press(move || {
                        if !disabled.get() {
                            spawn(async move {
                                if let Some(c) = pick_screen_color().await
                                    && !disabled.get()
                                {
                                    value.set(c.to_hex().to_lowercase())
                                }
                            });
                        }
                    }),
            )
            .child(
                view().flex_1().min_w(px(0.)).child(
                    field
                        .size(self.size)
                        .disabled(disabled)
                        .max_length(7)
                        .invalid(move || color(&draft.get()).is_none())
                        .on_change(move |s| {
                            if color(&s).is_some() {
                                value.set(s.to_lowercase())
                            }
                            draft.set(s)
                        })
                        .on_blur(commit)
                        .on_submit(commit),
                ),
            )
            .into_element()
    }
}
