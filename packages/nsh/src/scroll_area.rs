use crate::i18n::t;
use crate::navigation::key;
use crate::{paint, styles::color::*};
use nsh_core::prelude::*;

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum ScrollAxis {
    Vertical,
    Horizontal,
    Both,
}
pub struct ScrollArea {
    label: Reactive<SharedString>,
    axis: ScrollAxis,
    max_height: f32,
    child: AnyElement,
}
pub fn scroll_area(child: impl IntoElement) -> ScrollArea {
    ScrollArea {
        label: (|| t("navigation.scrollArea")).into_reactive(),
        axis: ScrollAxis::Vertical,
        max_height: 240.,
        child: child.into_element(),
    }
}
impl ScrollArea {
    pub fn label(mut self, label: impl Into<String>) -> Self {
        self.label = label.into().into_reactive();
        self
    }
    pub fn axis(mut self, axis: ScrollAxis) -> Self {
        self.axis = axis;
        self
    }
    pub fn max_height(mut self, height: f32) -> Self {
        self.max_height = height.max(0.);
        self
    }
}
impl IntoElement for ScrollArea {
    fn into_element(self) -> AnyElement {
        self.build().into_element()
    }
}
impl ScrollArea {
    pub(super) fn build(self) -> Scroll {
        let horizontal = element_ref();
        let vertical = element_ref();
        let axis = self.axis;
        let limit = self.max_height;
        let mut area = scroll()
            .role(AccessibilityRole::Region)
            .label(self.label)
            .focusable(true)
            .focus_visible(|s| {
                s.outline(px(2.))
                    .outline_offset(px(2.))
                    .outline_color(paint(FOCUS))
            })
            .max_w_full()
            .max_h(px(limit))
            .on_key_down(move |e: &KeyEvent| match key(e) {
                "ArrowLeft" if axis != ScrollAxis::Vertical => {
                    horizontal.scroll_by(point(px(-40.), px(0.)))
                }
                "ArrowRight" if axis != ScrollAxis::Vertical => {
                    horizontal.scroll_by(point(px(40.), px(0.)))
                }
                "ArrowUp" if axis != ScrollAxis::Horizontal => {
                    vertical.scroll_by(point(px(0.), px(-40.)))
                }
                "ArrowDown" if axis != ScrollAxis::Horizontal => {
                    vertical.scroll_by(point(px(0.), px(40.)))
                }
                "PageUp" if axis != ScrollAxis::Horizontal => {
                    vertical.scroll_by(point(px(0.), px(-limit)))
                }
                "PageDown" if axis != ScrollAxis::Horizontal => {
                    vertical.scroll_by(point(px(0.), px(limit)))
                }
                "Home" | "End" => {
                    let target = if axis == ScrollAxis::Horizontal {
                        horizontal
                    } else {
                        vertical
                    };
                    if key(e) == "Home" {
                        target.scroll_to(point(px(0.), px(0.)), false)
                    } else {
                        target.scroll_to_end(false)
                    }
                }
                _ => {}
            });
        area = match axis {
            ScrollAxis::Vertical => area.element_ref(&vertical).child(self.child),
            ScrollAxis::Horizontal => area.horizontal().element_ref(&horizontal).child(self.child),
            ScrollAxis::Both => area.element_ref(&vertical).child(
                scroll()
                    .element_ref(&horizontal)
                    .horizontal()
                    .child(self.child),
            ),
        };
        area
    }
}
