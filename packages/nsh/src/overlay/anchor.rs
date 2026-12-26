use crate::{
    OverlayClose, Size, paint,
    styles::{color::*, font, radius, spacing},
};
use nsh_core::prelude::*;
use std::rc::Rc;

pub(crate) fn trigger(label: impl IntoReactive<SharedString>, open: Option<Signal<bool>>) -> View {
    let label = label.into_reactive();
    view()
        .role(AccessibilityRole::Button)
        .label(label.clone())
        .focusable(true)
        .accessibility_state(move || AccessibilityState {
            expanded: open.map(|o| o.get()),
            ..Default::default()
        })
        .min_h(|| px(Size::Md.height()))
        .px(px(spacing::LG))
        .justify_center()
        .items_center()
        .rounded(px(radius::MD))
        .bg(paint(PRIMARY))
        .hover(|s| s.bg(paint(PRIMARY_HOVER)))
        .active(|s| s.bg(paint(PRIMARY_ACTIVE)))
        .cursor(nsh_core::Cursor::Pointer)
        .focus_visible(|s| {
            s.outline(px(2.0))
                .outline_offset(px(2.0))
                .outline_color(paint(FOCUS))
        })
        .child(
            text(label)
                .text_size(px(font::LABEL.size))
                .font_weight(FontWeight::MEDIUM)
                .text_color(paint(PRIMARY_FOREGROUND)),
        )
}

#[derive(Clone, Copy)]
pub(crate) struct Popup {
    pub(crate) anchor: ElementRef,
    pub(crate) target: ElementRef,
    pub(crate) open: Signal<bool>,
    pub(crate) close: OverlayClose,
}
impl Popup {
    pub(crate) fn new() -> Self {
        let anchor = element_ref();
        let target = element_ref();
        let open = signal(false);
        let close = OverlayClose(stored(Rc::new(move || {
            anchor.focus_back(target);
            open.set(false);
        }) as Rc<dyn Fn()>));
        Self {
            anchor,
            target,
            open,
            close,
        }
    }
    pub(crate) fn render(self, button: View, content: impl Fn() -> View + 'static) -> AnyElement {
        self.render_with_outside(button, move || self.open.set(false), content)
    }
    pub(crate) fn render_with_outside(
        self,
        button: View,
        outside: impl Fn() + Copy + 'static,
        content: impl Fn() -> View + 'static,
    ) -> AnyElement {
        let group = element_ref();
        let open = self.open;
        group.on_focus_out(move || {
            open.try_set(false);
        });
        view()
            .element_ref(&group)
            .child(button.element_ref(&self.anchor))
            .child(dynamic(move || {
                open.get().then(|| {
                    let room = signal(untracked(|| window().height.0));
                    overlay()
                        .anchor(&self.anchor)
                        .on_position(move |position: &OverlayPosition| {
                            room.set(position.available.height.0)
                        })
                        .align(Align::Start)
                        .offset(px(6.0))
                        .margin(px(spacing::SM))
                        .on_press_outside(move |_: &Point<Points>| outside())
                        .on_cancel(move || self.close.close())
                        .child(
                            scroll()
                                .max_h(move || px(room.get()))
                                .child(content().element_ref(&self.target)),
                        )
                })
            }))
            .into_element()
    }
}
