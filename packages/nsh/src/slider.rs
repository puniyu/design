use crate::{
    Size,
    input::field_options,
    paint,
    styles::{color::*, radius},
};
use nsh_core::prelude::*;

pub struct Slider {
    value: Signal<f64>,
    label: String,
    size: Size,
    disabled: Reactive<bool>,
    min: f64,
    max: f64,
    step: f64,
}
pub fn slider(value: Signal<f64>) -> Slider {
    Slider {
        value,
        label: String::new(),
        size: Size::Md,
        disabled: false.into_reactive(),
        min: 0.,
        max: 100.,
        step: 1.,
    }
}
impl Slider {
    field_options!();
    pub fn min(mut self, v: f64) -> Self {
        self.min = v;
        self
    }
    pub fn max(mut self, v: f64) -> Self {
        self.max = v;
        self
    }
    pub fn step(mut self, v: f64) -> Self {
        if v > 0. && v.is_finite() {
            self.step = v
        }
        self
    }
}
impl IntoElement for Slider {
    fn into_element(self) -> AnyElement {
        let width = signal(0f32);
        let min = self.min;
        let limit = self.max.max(min);
        let value = self.value;
        let step = self.step;
        let steps = ((limit - min) / step + 1e-10).floor();
        let max = (min + steps * step).min(limit);
        let disabled = computed(move || self.disabled.get() || steps == 0.);
        let snap = move |n: f64| (min + ((n - min) / step).round() * step).clamp(min, max);
        let current = move || snap(value.get());
        let change = move |n: f64| {
            if !disabled.get() {
                value.set(snap(n))
            }
        };
        let drag = move |e: &ResponderEvent| {
            let w = width.get() - 20.;
            if w > 0. {
                change(min + ((e.location.x.0 - 10.) / w) as f64 * (max - min))
            }
        };
        let offset = move || {
            px(if max > min {
                (width.get() - 20.).max(0.) * ((current() - min) / (max - min)).clamp(0., 1.) as f32
            } else {
                0.
            })
        };
        view()
            .role(AccessibilityRole::Adjustable)
            .label(self.label)
            .disabled(disabled)
            .focusable(move || !disabled.get())
            .accessibility_actions(
                ["increment", "decrement"]
                    .map(|name| nsh_core::AccessibilityActionDef {
                        name: name.into(),
                        label: None,
                    })
                    .to_vec(),
            )
            .on_accessibility_action(move |action: &str| match action {
                "increment" => change(current() + step),
                "decrement" => change(current() - step),
                _ => {}
            })
            .accessibility_value(move || {
                Some(nsh_core::AccessibilityValue {
                    min: Some(min as f32),
                    max: Some(max as f32),
                    now: Some(current() as f32),
                    ..Default::default()
                })
            })
            .group()
            .w_full()
            .h(move || px(self.size.height()))
            .justify_center()
            .rounded(px(radius::MD))
            .focus_visible(|s| {
                s.outline(px(2.))
                    .outline_offset(px(2.))
                    .outline_color(paint(FOCUS))
            })
            .on_layout(move |b: &nsh_core::Bounds<nsh_core::Points>| width.set(b.size.width.0))
            .pointer_events(PointerEvents::BoxOnly)
            .claim_touches(TouchClaim::on_start())
            .on_responder_grant(drag)
            .on_responder_move(drag)
            .on_key_down(move |e: &KeyEvent| match e.key.as_ref() {
                "ArrowLeft" | "ArrowDown" => change(current() - step),
                "ArrowRight" | "ArrowUp" => change(current() + step),
                "PageDown" => change(current() - 10. * step),
                "PageUp" => change(current() + 10. * step),
                "Home" => change(min),
                "End" => change(max),
                _ => {}
            })
            .child(
                view()
                    .h(px(6.))
                    .rounded(px(3.))
                    .bg(paint(BORDER_CONTROL))
                    .child(
                        view()
                            .h_full()
                            .w(move || px(offset().0 + 10.))
                            .rounded(px(3.))
                            .bg(move || {
                                paint(if disabled.get() {
                                    DISABLED_FOREGROUND
                                } else {
                                    FOCUS
                                })
                            }),
                    ),
            )
            .child(
                view()
                    .absolute()
                    .left(offset)
                    .w(px(20.))
                    .h(px(20.))
                    .rounded(px(10.))
                    .bg(move || {
                        paint(if disabled.get() {
                            DISABLED_BACKGROUND
                        } else {
                            PRIMARY
                        })
                    })
                    .group_hover(move |s| {
                        s.bg(move || {
                            paint(if disabled.get() {
                                DISABLED_BACKGROUND
                            } else {
                                PRIMARY_HOVER
                            })
                        })
                    })
                    .group_active(move |s| {
                        s.bg(move || {
                            paint(if disabled.get() {
                                DISABLED_BACKGROUND
                            } else {
                                PRIMARY_ACTIVE
                            })
                        })
                    })
                    .ring(px(1.))
                    .ring_color(paint(CHECKED_BORDER)),
            )
            .into_element()
    }
}
