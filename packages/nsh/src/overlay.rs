use crate::{
    Size,
    button::icon_control,
    i18n::t,
    paint,
    styles::{color::*, font, radius, shadow},
};
use nsh_core::prelude::*;
use std::{
    rc::Rc,
    time::{Duration, Instant},
};
pub(crate) mod anchor;

pub(crate) fn close_button(size: Size, key: &'static str) -> View {
    icon_control(
        size,
        move || t(key),
        || false,
        text("×")
            .text_size(px(size.icon()))
            .font_weight(FontWeight::MEDIUM)
            .line_height(nsh_core::LineHeight::Multiple(1.))
            .text_center()
            .text_color(paint(FOREGROUND)),
    )
}

pub(crate) fn elevation(token: shadow::Shadow) -> [BoxShadow; 1] {
    [BoxShadow {
        offset_x: px(0.0),
        offset_y: px(token.offset_y),
        blur: px(token.blur),
        spread: px(0.0),
        color: rgba((u32::from(token.opacity_percent) * 255 + 50) / 100).into(),
        inset: false,
    }]
}

pub(crate) fn panel() -> View {
    view()
        .bg(paint(SURFACE_RAISED))
        .rounded(px(radius::LG))
        .border_1()
        .border_color(paint(BORDER))
        .shadow(elevation(shadow::MD))
        .text_color(paint(FOREGROUND))
        .text_size(px(font::BODY.size))
}

#[derive(Clone, Copy)]
pub struct OverlayClose(pub(crate) Stored<Rc<dyn Fn()>>);
impl OverlayClose {
    pub fn close(self) {
        if let Some(f) = self.0.try_with(|f| f.clone()) {
            f()
        }
    }
}

pub(crate) type Slot = Box<dyn Fn(OverlayClose) -> AnyElement>;

pub(crate) fn timed(card: View, duration: u64, close: impl Fn() + Copy + 'static) -> View {
    if duration == 0 {
        return card;
    }
    let hover = signal(false);
    let focus = signal(false);
    let remaining = stored(Duration::from_millis(duration));
    let root = element_ref();
    root.on_focus_in(move || focus.set(true));
    root.on_focus_out(move || {
        focus.try_set(false);
    });
    effect(move || {
        if hover.get() || focus.get() {
            return;
        }
        let start = Instant::now();
        let delay = remaining.get();
        cleanup(move || {
            remaining.try_with(|left| *left = delay.saturating_sub(start.elapsed()));
        });
        spawn(async move {
            timer(delay).await;
            close()
        });
    });
    card.element_ref(&root)
        .on_mouse_enter(move |_: &MouseEvent| hover.set(true))
        .on_mouse_leave(move |_: &MouseEvent| hover.set(false))
}
