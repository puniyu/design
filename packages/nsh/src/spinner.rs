use crate::Size;
use crate::theme::body;
use nsh_core::{AccessibilityState, canvas::LineCap, prelude::*};
use puniyu_styles::color::FOCUS;

pub struct Spinner {
    size: Size,
    label: String,
}
pub fn spinner() -> Spinner {
    Spinner {
        size: Size::Md,
        label: "加载中".into(),
    }
}
impl Spinner {
    pub fn size(mut self, size: Size) -> Self {
        self.size = size;
        self
    }
    pub fn label(mut self, label: impl Into<String>) -> Self {
        self.label = label.into();
        self
    }
}
impl IntoElement for Spinner {
    fn into_element(self) -> AnyElement {
        let width = self.size.icon();
        let angle = animated_value(0.);
        effect(move || {
            if reduce_motion() {
                angle.set(0.);
            } else {
                angle.keyframes(
                    [Keyframe::at(0., 0.), Keyframe::at(1., 360.)],
                    KeyframeTiming::new(800.).easing(Easing::Linear).infinite(),
                );
            }
        });
        body()
            .role(AccessibilityRole::Status)
            .accessibility_state(AccessibilityState {
                busy: true,
                ..Default::default()
            })
            .flex_row()
            .items_center()
            .gap(px(8.))
            .child(
                canvas(move || {
                    Painter::new()
                        .scale(width / 24., width / 24.)
                        .stroke_color(rgb(if dark() { FOCUS.dark } else { FOCUS.light }))
                        .line_width(3.)
                        .line_cap(LineCap::Round)
                        .stroke_svg("M21 12A9 9 0 1 1 11.59 3.01")
                })
                .accessible(false)
                .w(px(width))
                .h(px(width))
                .flex_shrink_0()
                .bind_rotate(&angle),
            )
            .child(text(self.label).flex_shrink_1())
            .into_element()
    }
}
