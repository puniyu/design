use crate::{
    DrawerSide, OverlayClose, Size, Variant, button,
    overlay::{Slot, elevation, panel},
    styles::{color::*, shadow},
    toast_host,
};
use nsh_core::prelude::*;
use std::rc::Rc;

type Guard = Rc<dyn Fn() -> std::pin::Pin<Box<dyn Future<Output = bool>>>>;

pub struct Dialog {
    open: Signal<bool>,
    title: String,
    side: Option<DrawerSide>,
    body: Option<Slot>,
    footer: Option<Slot>,
    guard: Option<Guard>,
}

pub fn dialog(open: Signal<bool>, title: impl Into<String>) -> Dialog {
    Dialog {
        open,
        title: title.into(),
        side: None,
        body: None,
        footer: None,
        guard: None,
    }
}

impl Dialog {
    pub fn side(mut self, side: DrawerSide) -> Self {
        self.side = Some(side);
        self
    }
    pub fn body<E: IntoElement>(mut self, f: impl Fn(OverlayClose) -> E + 'static) -> Self {
        self.body = Some(Box::new(move |close| f(close).into_element()));
        self
    }
    pub fn footer<E: IntoElement>(mut self, f: impl Fn(OverlayClose) -> E + 'static) -> Self {
        self.footer = Some(Box::new(move |close| f(close).into_element()));
        self
    }
    pub fn before_close<F: Future<Output = bool> + 'static>(
        mut self,
        f: impl Fn() -> F + 'static,
    ) -> Self {
        self.guard = Some(Rc::new(move || Box::pin(f())));
        self
    }
}

impl IntoElement for Dialog {
    fn into_element(self) -> AnyElement {
        let open = self.open;
        dynamic(move || {
            open.get().then(|| {
                let pending = signal(false);
                let guard = self.guard.clone();
                let close = OverlayClose(stored(Rc::new(move || {
                    if pending.get_untracked() {
                        return;
                    }
                    if let Some(guard) = &guard {
                        pending.set(true);
                        let result = guard();
                        spawn(async move {
                            if result.await && pending.try_get() == Some(true) {
                                open.set(false);
                            } else {
                                pending.try_set(false);
                            }
                        });
                    } else {
                        open.set(false);
                    }
                }) as Rc<dyn Fn()>));
                let side = self.side;
                let padding = || {
                    px(if crate::size::narrow() {
                        crate::styles::spacing::LG
                    } else {
                        crate::styles::spacing::XL
                    })
                };
                let mut root =
                    view()
                        .flex_1()
                        .items_center()
                        .justify_center()
                        .bg(AdaptiveColor::new(
                            rgba((OVERLAY.light << 8) | u32::from(OVERLAY_ALPHA_LIGHT)),
                            rgba((OVERLAY.dark << 8) | u32::from(OVERLAY_ALPHA_DARK)),
                        ));
                let mut card = panel()
                    .p(padding)
                    .max_h_full()
                    .max_w_full()
                    .shadow(elevation(shadow::LG))
                    .role(AccessibilityRole::Dialog)
                    .label(self.title.clone());
                if let Some(side) = side {
                    let transition = crate::styles::motion::OVERLAY;
                    let [x1, y1, x2, y2] = transition.easing;
                    let offset = signal(untracked(|| {
                        if reduce_motion() {
                            0.0
                        } else {
                            match side {
                                DrawerSide::Left | DrawerSide::Top => -1.0,
                                DrawerSide::Right | DrawerSide::Bottom => 1.0,
                            }
                        }
                    }));
                    if offset.get_untracked() != 0.0 {
                        request_animation_frame(move |_| offset.set(0.0));
                    }
                    card = card
                        .rounded(px(0.0))
                        .transition_transform()
                        .duration(move || {
                            if reduce_motion() || offset.get() != 0.0 {
                                0.0
                            } else {
                                transition.duration_ms as f32
                            }
                        })
                        .ease_bezier(x1, y1, x2, y2);
                    match side {
                        DrawerSide::Left | DrawerSide::Right => {
                            card = card
                                .w(px(420.0))
                                .h_full()
                                .translate_x(move || relative(offset.get()));
                            root = if side == DrawerSide::Left {
                                root.items_start()
                            } else {
                                root.items_end()
                            };
                        }
                        DrawerSide::Top | DrawerSide::Bottom => {
                            card = card.w_full().translate_y(move || relative(offset.get()));
                            root = if side == DrawerSide::Top {
                                root.justify_start()
                            } else {
                                root.justify_end()
                            };
                        }
                    }
                } else {
                    root = root.p(px(16.0));
                    card = card.w(px(480.0));
                }
                card = card.child(
                    text(self.title.clone())
                        .role(AccessibilityRole::Header)
                        .text_size(px(16.0))
                        .font_weight(FontWeight::SEMIBOLD)
                        .pr(px(48.0))
                        .min_h(|| px(Size::Md.height()))
                        .mb(px(16.0)),
                );
                if let Some(body) = &self.body {
                    let mut content = scroll().flex_shrink_1().child(body(close));
                    if matches!(side, Some(DrawerSide::Left | DrawerSide::Right)) {
                        content = content.flex_1();
                    }
                    card = card.child(content);
                }
                if let Some(footer) = &self.footer {
                    card = card.child(
                        view()
                            .mt(px(24.0))
                            .flex_row()
                            .flex_wrap()
                            .justify_end()
                            .gap(px(8.0))
                            .child(footer(close)),
                    );
                }
                card = card.child(
                    view().absolute().top(padding).right(padding).child(
                        button("×")
                            .variant(Variant::Ghost)
                            .aria_label("关闭")
                            .on_press(move || close.close()),
                    ),
                );
                nsh_core::element::modal()
                    .animation(move || {
                        if side.is_some() || reduce_motion() {
                            ModalAnimation::None
                        } else {
                            ModalAnimation::Fade
                        }
                    })
                    .auto_focus(true)
                    .close_on_escape(false)
                    .close_on_swipe(false)
                    .close_on_backdrop_press(false)
                    .on_cancel(move || close.close())
                    .child(root.child(card).child(toast_host()))
            })
        })
    }
}
