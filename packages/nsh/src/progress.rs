use crate::i18n::t;
use crate::paint;
use crate::theme::body;
use nsh_core::{AccessibilityState, AccessibilityValue, prelude::*};
use puniyu_styles::{color::*, radius, spacing};

pub struct Progress {
    value: f32,
    indeterminate: bool,
    label: String,
}
pub fn progress(value: f32) -> Progress {
    Progress {
        value,
        indeterminate: false,
        label: String::new(),
    }
}
impl Progress {
    pub fn label(mut self, label: impl Into<String>) -> Self {
        self.label = label.into();
        self
    }
    pub fn indeterminate(mut self, value: bool) -> Self {
        self.indeterminate = value;
        self
    }
}
impl IntoElement for Progress {
    fn into_element(self) -> AnyElement {
        let busy = self.indeterminate;
        let percent = if self.value.is_nan() {
            0.
        } else {
            self.value.clamp(0., 100.)
        };
        let label: Reactive<SharedString> = (move || {
            if self.label.is_empty() {
                t(if busy {
                    "display.processing"
                } else {
                    "display.progress"
                })
            } else {
                self.label.clone()
            }
        })
        .into_reactive();
        let caption = if busy {
            label.clone()
        } else {
            Reactive::Static(format!("{percent}%").into())
        };
        let mut fill = view().rounded_full().h(px(8.)).bg(paint(FOCUS));
        if busy {
            let offset = animated_value(0.);
            let width = signal(0.);
            effect(move || {
                let distance = width.get() * 1.5;
                if reduce_motion() || distance == 0. {
                    offset.set(distance / 2.);
                } else {
                    offset.keyframes(
                        [Keyframe::at(0., 0.), Keyframe::at(1., distance)],
                        KeyframeTiming::new(1200.)
                            .easing(Easing::EaseInOut)
                            .direction(PlaybackDirection::Alternate)
                            .infinite(),
                    );
                }
            });
            fill = fill
                .w(relative(0.4))
                .on_layout(move |bounds: &nsh_core::Bounds<nsh_core::Points>| {
                    width.set(bounds.size.width.0)
                })
                .bind_translate_x(&offset);
        } else {
            fill = fill.w(relative(percent / 100.));
        }
        body()
            .flex_row()
            .items_center()
            .gap(px(spacing::MD))
            .w_full()
            .role(AccessibilityRole::Progressbar)
            .label(label)
            .accessibility_state(AccessibilityState {
                busy,
                ..Default::default()
            })
            .accessibility_value(Some(AccessibilityValue {
                min: Some(0.),
                max: Some(100.),
                now: (!busy).then_some(percent),
                ..Default::default()
            }))
            .child(
                view()
                    .flex_1()
                    .min_w(px(32.))
                    .rounded(px(radius::MD))
                    .overflow_hidden()
                    .bg(paint(SURFACE_MUTED))
                    .ring_inset()
                    .ring(px(1.))
                    .ring_color(paint(BORDER_CONTROL))
                    .child(fill),
            )
            .child(text(caption).tabular_nums().flex_shrink_1())
            .into_element()
    }
}
