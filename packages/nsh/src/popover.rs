use crate::{
    OverlayClose,
    overlay::{
        Slot,
        anchor::{Popup, trigger},
        panel,
    },
};
use nsh_core::prelude::*;
use puniyu_styles::spacing;

pub struct Popover {
    label: Reactive<SharedString>,
    pub(crate) title: Reactive<SharedString>,
    pub(crate) confirmation: bool,
    body: Slot,
}
pub fn popover<E: IntoElement>(
    label: impl IntoReactive<SharedString>,
    body: impl Fn(OverlayClose) -> E + 'static,
) -> Popover {
    let label = label.into_reactive();
    Popover {
        title: label.clone(),
        label,
        confirmation: false,
        body: Box::new(move |close| body(close).into_element()),
    }
}
impl IntoElement for Popover {
    fn into_element(self) -> AnyElement {
        let popup = Popup::new();
        let open = popup.open;
        let focus = stored(false);
        let trigger = trigger(self.label, Some(open)).on_press(move |event: &PressEvent| {
            focus.replace(self.confirmation || event.clicks == 0);
            open.update(|x| *x = !*x)
        });
        popup.render(trigger, move || {
            let first = stored(true);
            panel()
                .role(AccessibilityRole::Dialog)
                .label(self.title.clone())
                .w(px(280.0))
                .max_w(|| px((window().width.0 - 2.0 * spacing::SM).max(0.0)))
                .p(px(spacing::LG))
                .gap(px(spacing::LG))
                .on_layout(move |_: &Bounds<Points>| {
                    if first.replace(false) && focus.get() {
                        popup.anchor.focus_past(None, true);
                    }
                })
                .child((self.body)(popup.close))
        })
    }
}
