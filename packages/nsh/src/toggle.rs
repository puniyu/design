use crate::{
    Size,
    choice::{Change, capture},
    paint,
    styles::{color::*, font, icon, radius, spacing},
};
use nsh_core::{AccessibilityState, Checked, KeyEvent, prelude::*};
use std::rc::Rc;
#[derive(Clone, Copy, PartialEq)]
pub(crate) enum Kind {
    Checkbox,
    Radio,
    Switch,
    Segment,
}
pub struct ChoiceToggle {
    pub(crate) kind: Kind,
    label: String,
    checked: Reactive<bool>,
    mixed: Reactive<bool>,
    size: Size,
    disabled: Reactive<bool>,
    change: Change<bool>,
}
impl ChoiceToggle {
    pub(crate) fn new(kind: Kind, label: impl Into<String>) -> Self {
        ChoiceToggle {
            kind,
            label: label.into(),
            checked: false.into_reactive(),
            mixed: false.into_reactive(),
            size: Size::Md,
            disabled: false.into_reactive(),
            change: Rc::new(|_| {}),
        }
    }

    pub fn checked(mut self, value: impl IntoReactive<bool>) -> Self {
        self.checked = value.into_reactive();
        self
    }
    pub fn indeterminate(mut self, value: impl IntoReactive<bool>) -> Self {
        self.mixed = value.into_reactive();
        self
    }
    pub fn disabled(mut self, value: impl IntoReactive<bool>) -> Self {
        self.disabled = value.into_reactive();
        self
    }
    pub fn size(mut self, size: Size) -> Self {
        self.size = size;
        self
    }
    pub fn on_value_change(mut self, f: impl Fn(bool) + 'static) -> Self {
        self.change = Rc::new(f);
        self
    }
    pub(crate) fn render(
        self,
        focus: ElementRef,
        keys: impl Fn(&KeyEvent) + 'static,
    ) -> AnyElement {
        let kind = self.kind;
        let disabled = computed(move || self.disabled.get());
        let checked = computed(move || self.checked.get());
        let mixed = computed(move || kind == Kind::Checkbox && self.mixed.get());
        let selected = move || checked.get() || mixed.get();
        let segment = kind == Kind::Segment;
        let dim = match self.size {
            Size::Sm => icon::SM,
            Size::Md => icon::MD,
            Size::Lg => icon::LG,
        };
        let fg = move || {
            paint(if disabled.get() {
                DISABLED_FOREGROUND
            } else if selected() {
                PRIMARY_FOREGROUND
            } else {
                FOREGROUND_SECONDARY
            })
        };
        let fill = move |state| {
            if disabled.get() {
                paint(DISABLED_BACKGROUND)
            } else if selected() {
                paint(match state {
                    1 => PRIMARY_HOVER,
                    2 => PRIMARY_ACTIVE,
                    _ => PRIMARY,
                })
            } else {
                match state {
                    1 => paint(SURFACE_HOVER),
                    2 => paint(SURFACE_ACTIVE),
                    _ if segment => AdaptiveColor::TRANSPARENT,
                    _ => paint(SURFACE),
                }
            }
        };
        let border = move || {
            paint(if disabled.get() {
                DISABLED_FOREGROUND
            } else if selected() {
                CHECKED_BORDER
            } else {
                BORDER_CONTROL
            })
        };
        let role = match kind {
            Kind::Checkbox => AccessibilityRole::Checkbox,
            Kind::Switch => AccessibilityRole::Switch,
            _ => AccessibilityRole::Radio,
        };
        let mut row = view()
            .role(role)
            .label(self.label.clone())
            .element_ref(&focus)
            .focusable(move || !disabled.get())
            .disabled(disabled)
            .accessibility_state(move || AccessibilityState {
                disabled: disabled.get(),
                checked: Some(if mixed.get() {
                    Checked::Mixed
                } else if checked.get() {
                    Checked::True
                } else {
                    Checked::False
                }),
                ..Default::default()
            })
            .flex_row()
            .gap(px(spacing::SM))
            .items_center()
            .min_h(move || px(self.size.height()))
            .rounded(px(radius::SM))
            .cursor(move || {
                if disabled.get() {
                    nsh_core::Cursor::NotAllowed
                } else {
                    nsh_core::Cursor::Pointer
                }
            })
            .focus_visible(|s| {
                s.outline(px(2.))
                    .outline_offset(px(2.))
                    .outline_color(paint(FOCUS))
            })
            .on_key_down(keys)
            .on_press(move || {
                if !disabled.get()
                    && (!matches!(kind, Kind::Radio | Kind::Segment) || !checked.get())
                {
                    (self.change)(!checked.get())
                }
            });
        if matches!(kind, Kind::Radio | Kind::Segment) {
            row = row.capture_keys(capture(&["up", "down", "left", "right"]));
        }
        if segment {
            row = row
                .px(px(spacing::MD))
                .justify_center()
                .bg(move || fill(0))
                .hover(move |s| s.bg(move || fill(1)))
                .active(move |s| s.bg(move || fill(2)))
                .ring_inset()
                .ring(move || px(if selected() { 1. } else { 0. }))
                .ring_color(border)
        } else {
            let mark = view()
                .w(px(if kind == Kind::Switch { 1.8 * dim } else { dim }))
                .h(px(dim))
                .rounded(px(if kind == Kind::Checkbox {
                    radius::XS
                } else {
                    dim
                }))
                .items_center()
                .justify_center()
                .ring_inset()
                .ring(px(1.))
                .ring_color(border)
                .bg(move || fill(0))
                .hover(move |s| s.bg(move || fill(1)))
                .active(move |s| s.bg(move || fill(2)));
            row = row.child(match kind {
                Kind::Switch => mark.child(
                    view()
                        .absolute()
                        .left(move || px(if checked.get() { dim * 0.8 + 3. } else { 3. }))
                        .w(px(dim - 6.))
                        .h(px(dim - 6.))
                        .rounded(px(dim))
                        .bg(fg),
                ),
                Kind::Radio => mark.child(when(checked, move || {
                    view()
                        .w(px(dim / 2.))
                        .h(px(dim / 2.))
                        .rounded(px(dim))
                        .bg(fg)
                })),
                _ => mark.child(
                    text(move || {
                        if mixed.get() {
                            "−"
                        } else if checked.get() {
                            "✓"
                        } else {
                            ""
                        }
                    })
                    .text_size(px(dim * 0.8))
                    .text_color(fg),
                ),
            });
        }
        row.child(
            text(self.label)
                .text_size(px(font::LABEL_SIZE))
                .text_color(move || {
                    if disabled.get() || segment && selected() {
                        fg()
                    } else {
                        paint(FOREGROUND)
                    }
                }),
        )
        .into_element()
    }
}
impl IntoElement for ChoiceToggle {
    fn into_element(self) -> AnyElement {
        self.render(element_ref(), |_| {})
    }
}
