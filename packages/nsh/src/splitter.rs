use crate::i18n::t;
use crate::navigation::key;
use crate::styles::{radius, size};
use crate::{paint, styles::color::*};
use nsh_core::prelude::*;

use nsh_core::{AccessibilityValue, TouchEvent, TouchPhase};
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum SplitAxis {
    Horizontal,
    Vertical,
}
pub struct Splitter {
    value: Signal<i32>,
    axis: SplitAxis,
    min: i32,
    max: i32,
    label: Reactive<SharedString>,
    first: AnyElement,
    second: AnyElement,
}
pub fn splitter(value: Signal<i32>, first: impl IntoElement, second: impl IntoElement) -> Splitter {
    Splitter {
        value,
        axis: SplitAxis::Horizontal,
        min: 0,
        max: 100,
        label: (|| t("navigation.splitter")).into_reactive(),
        first: first.into_element(),
        second: second.into_element(),
    }
}
impl Splitter {
    pub fn axis(mut self, v: SplitAxis) -> Self {
        self.axis = v;
        self
    }
    pub fn min(mut self, v: i32) -> Self {
        self.min = v;
        self
    }
    pub fn max(mut self, v: i32) -> Self {
        self.max = v;
        self
    }
    pub fn label(mut self, v: impl Into<String>) -> Self {
        self.label = v.into().into_reactive();
        self
    }
}
impl IntoElement for Splitter {
    fn into_element(self) -> AnyElement {
        let Self {
            value,
            axis,
            min,
            max,
            label,
            first,
            second,
        } = self;
        let min = min.clamp(0, 100);
        let max = max.clamp(min, 100);
        let vertical = axis == SplitAxis::Vertical;
        let position = move || value.get().clamp(min, max);
        let update = move |v: i32| {
            let v = v.clamp(min, max);
            if position() != v {
                value.set(v)
            }
        };
        let length = signal(0.);
        let drag = signal(None::<(u32, f32, i32)>);
        let thickness = || {
            if crate::Size::Md.height() == size::LG {
                44.
            } else {
                28.
            }
        };
        let mut root = view()
            .w_full()
            .min_h(px(44.))
            .on_layout(move |b: &Bounds<Points>| {
                length.set(if vertical {
                    b.size.height.0
                } else {
                    b.size.width.0
                })
            });
        let mut handle = view()
            .role(AccessibilityRole::Adjustable)
            .label(label)
            .focusable(true)
            .accessibility_value(move || {
                Some(AccessibilityValue {
                    min: Some(min as f32),
                    max: Some(max as f32),
                    now: Some(position() as f32),
                    text: Some(format!("{}%", position()).into()),
                    ..Default::default()
                })
            })
            .items_center()
            .justify_center()
            .flex_shrink_0()
            .rounded(px(radius::MD))
            .cursor(if vertical {
                Cursor::RowResize
            } else {
                Cursor::ColResize
            })
            .hover(|s| s.bg(paint(SURFACE_HOVER)))
            .active(|s| s.bg(paint(SURFACE_ACTIVE)))
            .focus_visible(|s| {
                s.outline(px(2.))
                    .outline_offset(px(2.))
                    .outline_color(paint(FOCUS))
            })
            .on_key_down(move |e: &KeyEvent| match key(e) {
                "Home" => update(min),
                "End" => update(max),
                "ArrowUp" if vertical => update(position() - 1),
                "ArrowDown" if vertical => update(position() + 1),
                "ArrowLeft" if !vertical => update(position() - 1),
                "ArrowRight" if !vertical => update(position() + 1),
                _ => {}
            })
            .claim_touches(TouchClaim::on_start())
            .on_touch(move |e: &TouchEvent| {
                if e.phase == TouchPhase::Cancel {
                    drag.set(None);
                    return;
                }
                for p in e.points.iter().filter(|p| p.changed) {
                    let at = if vertical { p.page.y.0 } else { p.page.x.0 };
                    match (e.phase, drag.get()) {
                        (TouchPhase::Start, None) => drag.set(Some((p.id, at, position()))),
                        (TouchPhase::Move, Some((id, start, v))) if id == p.id => {
                            let space = length.get() - thickness();
                            if space > 0. {
                                update(v + ((at - start) * 100. / space).round() as i32)
                            }
                        }
                        (TouchPhase::End, Some((id, ..))) if id == p.id => drag.set(None),
                        _ => {}
                    }
                }
            });
        if vertical {
            root = root.h(px(240.));
            handle = handle.h(move || px(thickness()))
        } else {
            root = root.flex_row();
            handle = handle.w(move || px(thickness()))
        }
        let bar = view()
            .bg(paint(FOREGROUND_SECONDARY))
            .rounded(px(4.))
            .w(px(if vertical { 32. } else { 4. }))
            .h(px(if vertical { 4. } else { 32. }));
        let pane = |child: AnyElement, first: bool| {
            scroll()
                .min_w(px(0.))
                .min_h(px(0.))
                .flex_1()
                .flex_grow(move || {
                    if first {
                        position() as f32
                    } else {
                        (100 - position()) as f32
                    }
                })
                .child(child)
        };
        root.child(pane(first, true))
            .child(handle.child(bar))
            .child(pane(second, false))
            .into_element()
    }
}
