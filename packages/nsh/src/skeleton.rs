use crate::paint;
use nsh_core::prelude::*;
use puniyu_styles::{color::BORDER, font, radius, size, spacing};

pub struct Skeleton {
    lines: usize,
    circle: bool,
    radius: f32,
}
pub fn skeleton() -> Skeleton {
    Skeleton {
        lines: 1,
        circle: false,
        radius: radius::SM,
    }
}
impl Skeleton {
    pub fn lines(mut self, lines: usize) -> Self {
        self.lines = lines;
        self
    }
    pub fn circle(mut self, circle: bool) -> Self {
        self.circle = circle;
        self
    }
    pub fn radius(mut self, radius: f32) -> Self {
        self.radius = radius;
        self
    }
}
impl IntoElement for Skeleton {
    fn into_element(self) -> AnyElement {
        let opacity = animated_value(1.);
        effect(move || {
            if reduce_motion() {
                opacity.set(1.);
            } else {
                opacity.keyframes(
                    [Keyframe::at(0., 1.), Keyframe::at(1., 0.5)],
                    KeyframeTiming::new(800.)
                        .easing(Easing::EaseInOut)
                        .direction(PlaybackDirection::Alternate)
                        .infinite(),
                );
            }
        });
        let mut frame = view().accessible(false).bind_opacity(&opacity);
        if self.circle {
            return frame
                .w(px(size::LG))
                .h(px(size::LG))
                .flex_shrink_0()
                .rounded_full()
                .bg(paint(BORDER))
                .into_element();
        }
        frame = frame.w_full().gap(px(spacing::SM));
        for i in 0..self.lines {
            frame = frame.child(
                view()
                    .min_h(px(font::BODY.size))
                    .rounded(px(self.radius))
                    .bg(paint(BORDER))
                    .w(relative(if i > 0 && i + 1 == self.lines {
                        0.64
                    } else {
                        1.
                    })),
            );
        }
        frame.into_element()
    }
}
