mod group;
mod style;

use super::{Size, paint};
pub use group::{ButtonGroup, button_group};
use nsh_core::{AccessibilityState, prelude::*};
use puniyu_styles::{color::*, font, radius, spacing};
use style::Interaction;

#[derive(Clone, Copy, PartialEq, Eq, Debug, Default)]
pub enum Variant {
    #[default]
    Primary,
    Secondary,
    Ghost,
    Danger,
}
pub struct Button {
    label: Reactive<SharedString>,
    aria_label: Option<Reactive<SharedString>>,
    variant: Variant,
    brand: Brand,
    size: Size,
    loading: Reactive<bool>,
    disabled: Reactive<bool>,
    press: Option<Box<dyn Fn()>>,
}
pub fn button(label: impl Into<String>) -> Button {
    reactive_button(Reactive::Static(label.into().into()))
}

pub(crate) fn reactive_button(label: Reactive<SharedString>) -> Button {
    Button {
        label,
        aria_label: None,
        variant: Variant::Primary,
        brand: Brand::default(),
        size: Size::Md,
        loading: Reactive::Static(false),
        disabled: Reactive::Static(false),
        press: None,
    }
}
impl Button {
    pub fn aria_label(self, label: impl Into<String>) -> Self {
        self.reactive_aria_label(Reactive::Static(label.into().into()))
    }
    pub(crate) fn reactive_aria_label(mut self, label: impl IntoReactive<SharedString>) -> Self {
        self.aria_label = Some(label.into_reactive());
        self
    }
    pub fn variant(mut self, variant: Variant) -> Self {
        self.variant = variant;
        self
    }
    pub fn size(mut self, size: Size) -> Self {
        self.size = size;
        self
    }
    pub fn brand(mut self, brand: Brand) -> Self {
        self.brand = brand;
        self
    }
    pub fn loading(mut self, value: impl IntoReactive<bool>) -> Self {
        self.loading = value.into_reactive();
        self
    }
    pub fn disabled(mut self, value: impl IntoReactive<bool>) -> Self {
        self.disabled = value.into_reactive();
        self
    }
    pub fn on_press(mut self, f: impl Fn() + 'static) -> Self {
        self.press = Some(Box::new(f));
        self
    }
}
impl IntoElement for Button {
    fn into_element(self) -> AnyElement {
        let disabled = computed(move || self.disabled.get());
        let busy = computed(move || !disabled.get() && self.loading.get());
        let blocked = move || disabled.get() || busy.get();
        let icon = self.aria_label.is_some()
            && matches!(&self.label, Reactive::Static(label) if label.chars().count() == 1);
        let height = move || self.size.height();
        let colors = self.variant.colors(self.brand);
        let foreground = move || colors.foreground(disabled.get());
        let background =
            move |interaction| colors.background(disabled.get(), busy.get(), interaction);
        let inset = icon && self.variant == Variant::Ghost;
        let name = self.aria_label.unwrap_or_else(|| self.label.clone());
        let label = text(self.label)
            .text_size(px(if icon {
                self.size.icon()
            } else {
                font::LABEL_SIZE
            }))
            .font_weight(FontWeight::MEDIUM)
            .line_height(nsh_core::LineHeight::Multiple(if inset {
                1.
            } else {
                font::LABEL_LINE_HEIGHT
            }))
            .text_center()
            .text_color(foreground);
        let face = if inset {
            icon_target(self.size, blocked, label, move || {
                background(Interaction::Idle)
            })
        } else {
            view()
                .bg(move || background(Interaction::Idle))
                .hover(move |s| s.bg(move || background(Interaction::Hovered)))
                .active(move |s| s.bg(move || background(Interaction::Pressed)))
                .child(label)
        };
        let mut node = face
            .role(AccessibilityRole::Button)
            .label(name)
            .focusable(move || !disabled.get())
            .disabled(disabled)
            .accessibility_state(move || AccessibilityState {
                disabled: disabled.get(),
                busy: busy.get(),
                ..Default::default()
            })
            .min_h(move || px(height()))
            .min_w(move || {
                px(if icon || crate::size::large_targets() {
                    height()
                } else {
                    0.0
                })
            })
            .max_w_full()
            .px(px(if icon {
                0.0
            } else if self.size == Size::Sm {
                spacing::MD
            } else {
                spacing::LG
            }))
            .items_center()
            .justify_center()
            .rounded(px(radius::MD))
            .cursor(move || {
                if disabled.get() {
                    nsh_core::Cursor::NotAllowed
                } else if busy.get() {
                    nsh_core::Cursor::Progress
                } else {
                    nsh_core::Cursor::Pointer
                }
            })
            .focus_visible(|s| {
                s.outline(px(2.0))
                    .outline_offset(px(2.0))
                    .outline_color(paint(FOCUS))
            })
            .on_press(move || {
                if !blocked()
                    && let Some(f) = &self.press
                {
                    f();
                }
            })
            .child(when(busy, move || {
                let offset = animated_value(0.0);
                let width = signal(0.0);
                effect(move || {
                    let distance = width.get() * 0.8;
                    if reduce_motion() || distance == 0.0 {
                        offset.set(0.0);
                    } else {
                        offset.keyframes(
                            [Keyframe::at(0.0, -distance), Keyframe::at(1.0, distance)],
                            KeyframeTiming::new(800.0)
                                .easing(Easing::EaseInOut)
                                .direction(PlaybackDirection::Alternate)
                                .infinite(),
                        );
                    }
                });
                view()
                    .on_layout(move |bounds: &nsh_core::Bounds<nsh_core::Points>| {
                        width.set(bounds.size.width.0)
                    })
                    .bind_translate_x(&offset)
                    .absolute()
                    .bottom(px(2.0))
                    .w(relative(0.3))
                    .h(px(2.0))
                    .rounded(px(2.0))
                    .bg(foreground())
            }));
        if self.variant == Variant::Secondary {
            let border = move || {
                paint(if blocked() {
                    BORDER_CONTROL
                } else {
                    FOREGROUND_SECONDARY
                })
            };
            node = node
                .ring_inset()
                .ring(move || px(if disabled.get() { 0.0 } else { 1.0 }))
                .ring_color(paint(BORDER_CONTROL))
                .hover(move |s| s.ring_color(border))
                .active(move |s| s.ring_color(border));
        }
        if self.variant == Variant::Danger {
            node = node
                .ring_inset()
                .ring_color(foreground)
                .hover(move |s| s.ring(move || px(if blocked() { 0.0 } else { 1.0 })))
                .active(move |s| s.ring(move || px(if blocked() { 0.0 } else { 2.0 })));
        }
        node.into_element()
    }
}

fn icon_target(
    size: Size,
    blocked: impl Fn() -> bool + Copy + 'static,
    glyph: impl IntoElement,
    base: impl Fn() -> AdaptiveColor + Copy + 'static,
) -> View {
    use puniyu_styles::icon;
    let (side, radius) = match size {
        Size::Sm => (icon::BG_SM, icon::RADIUS_SM),
        Size::Md => (icon::BG_MD, icon::RADIUS_MD),
        Size::Lg => (icon::BG_LG, icon::RADIUS_LG),
    };
    let fill = move |color| if blocked() { base() } else { paint(color) };
    view()
        .group()
        .flex_shrink_0()
        .w(move || px(size.height()))
        .h(move || px(size.height()))
        .items_center()
        .justify_center()
        .child(
            view()
                .w(px(side))
                .h(px(side))
                .rounded(px(radius))
                .items_center()
                .justify_center()
                .bg(base)
                .group_hover(move |s| s.bg(move || fill(SURFACE_HOVER)))
                .group_active(move |s| s.bg(move || fill(SURFACE_ACTIVE)))
                .child(glyph),
        )
}

pub(crate) fn icon_control(
    size: Size,
    label: impl IntoReactive<SharedString>,
    disabled: impl Fn() -> bool + Copy + 'static,
    glyph: impl IntoElement,
) -> View {
    icon_target(size, disabled, glyph, || AdaptiveColor::TRANSPARENT)
        .role(AccessibilityRole::Button)
        .label(label)
        .disabled(disabled)
        .focusable(move || !disabled())
        .cursor(move || {
            if disabled() {
                Cursor::NotAllowed
            } else {
                Cursor::Pointer
            }
        })
        .rounded(px(radius::MD))
        .focus_visible(|s| {
            s.outline(px(2.))
                .outline_offset(px(2.))
                .outline_color(paint(FOCUS))
        })
}
