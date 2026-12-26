use crate::{
    paint,
    styles::{color::*, font, radius, spacing},
};
use nsh_core::prelude::*;

pub(crate) fn control(
    label: impl IntoReactive<SharedString>,
    disabled: impl IntoReactive<bool>,
    selected: impl IntoReactive<bool>,
) -> View {
    let disabled = disabled.into_reactive();
    let disabled = computed(move || disabled.get());
    let selected = selected.into_reactive();
    let selected = computed(move || selected.get());
    let background = move |color| {
        if disabled.get() {
            paint(DISABLED_BACKGROUND)
        } else if selected.get() {
            paint(ACCENT_BACKGROUND)
        } else {
            color
        }
    };
    view()
        .flex_row()
        .items_center()
        .justify_center()
        .min_h(move || px(crate::Size::Md.height()))
        .min_w(move || px(crate::Size::Md.height()))
        .px(px(spacing::SM))
        .rounded(px(radius::MD))
        .role(AccessibilityRole::Button)
        .label(label)
        .disabled(disabled)
        .focusable(move || !disabled.get())
        .cursor(move || {
            if disabled.get() {
                Cursor::NotAllowed
            } else {
                Cursor::Pointer
            }
        })
        .bg(move || background(AdaptiveColor::TRANSPARENT))
        .hover(move |s| s.bg(move || background(paint(SURFACE_HOVER))))
        .active(move |s| s.bg(move || background(paint(SURFACE_ACTIVE))))
        .focus_visible(|s| {
            s.outline(px(2.))
                .outline_offset(px(2.))
                .outline_color(paint(FOCUS))
        })
}
pub(crate) fn caption(
    label: impl IntoReactive<SharedString>,
    disabled: bool,
    selected: impl Fn() -> bool + Copy + 'static,
) -> impl IntoElement {
    let label = label.into_reactive();
    dynamic(move || {
        text(label.get())
            .font_weight(if selected() {
                FontWeight::BOLD
            } else {
                FontWeight::NORMAL
            })
            .text_size(px(font::LABEL_SIZE))
            .text_color(move || {
                paint(if disabled {
                    DISABLED_FOREGROUND
                } else if selected() {
                    ACCENT_FOREGROUND
                } else {
                    FOREGROUND
                })
            })
    })
}
pub(crate) fn key(e: &KeyEvent) -> &str {
    if e.is_composing || e.modifiers.alt || e.modifiers.ctrl || e.modifiers.cmd {
        ""
    } else {
        &e.key
    }
}

pub(crate) fn toggle<T: Clone + PartialEq + 'static>(state: Signal<Vec<T>>, v: &T, multiple: bool) {
    let mut list = state.get();
    if !multiple {
        list.truncate(1)
    }
    if list.contains(v) {
        list.retain(|x| x != v)
    } else {
        if !multiple {
            list.clear()
        }
        list.push(v.clone())
    }
    state.set(list)
}

pub struct NavigationItem<T> {
    pub(crate) value: T,
    pub(crate) label: String,
    pub(crate) disabled: bool,
}
impl<T> NavigationItem<T> {
    pub fn new(value: T, label: impl Into<String>) -> Self {
        Self {
            value,
            label: label.into(),
            disabled: false,
        }
    }
    pub fn disabled(mut self, value: bool) -> Self {
        self.disabled = value;
        self
    }
}
