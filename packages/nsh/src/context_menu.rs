use crate::{
    Size,
    overlay::{anchor::Popup, panel},
    paint,
    styles::{color::*, radius},
};
use nsh_core::prelude::*;
use std::rc::Rc;

use nsh_core::keymap::Keystroke;
pub struct ContextMenuItem {
    label: String,
    value: String,
    disabled: bool,
}
impl ContextMenuItem {
    pub fn new(label: impl Into<String>, value: impl Into<String>) -> Self {
        Self {
            label: label.into(),
            value: value.into(),
            disabled: false,
        }
    }
    pub fn disabled(mut self, disabled: bool) -> Self {
        self.disabled = disabled;
        self
    }
}
pub struct ContextMenu {
    label: String,
    items: Vec<ContextMenuItem>,
    disabled: bool,
    select: Rc<dyn Fn(String)>,
}
pub fn context_menu(
    label: impl Into<String>,
    items: impl IntoIterator<Item = ContextMenuItem>,
) -> ContextMenu {
    ContextMenu {
        label: label.into(),
        items: items.into_iter().collect(),
        disabled: false,
        select: Rc::new(|_| {}),
    }
}
impl ContextMenu {
    pub fn disabled(mut self, disabled: bool) -> Self {
        self.disabled = disabled;
        self
    }
    pub fn on_select(mut self, f: impl Fn(String) + 'static) -> Self {
        self.select = Rc::new(f);
        self
    }
}
impl IntoElement for ContextMenu {
    fn into_element(self) -> AnyElement {
        let popup = Popup::new();
        let open = popup.open;
        let refs = stored(
            self.items
                .iter()
                .map(|i| (!i.disabled).then(element_ref))
                .collect::<Vec<_>>(),
        );
        let active = stored(0usize);
        let navigate = move |key: &str| {
            let mut enabled = refs
                .get()
                .into_iter()
                .enumerate()
                .filter_map(|(i, r)| r.map(|r| (i, r)))
                .collect::<Vec<_>>();
            if enabled.is_empty() {
                open.set(true);
                return;
            }
            let current = active.get();
            if matches!(key, "ArrowUp" | "End") {
                enabled.reverse();
            }
            let index = if open.get_untracked() && key.starts_with("Arrow") {
                enabled
                    .iter()
                    .position(|(i, _)| *i == current)
                    .map_or(0, |i| (i + 1) % enabled.len())
            } else {
                0
            };
            let (i, r) = enabled[index];
            active.replace(i);
            if open.get_untracked() {
                r.focus()
            } else {
                open.set(true)
            }
        };
        let keys = || {
            KeyCapture::keys(
                ["up", "down", "home", "end", "tab", "shift+tab"]
                    .into_iter()
                    .map(|s| Keystroke::parse_with(s, false).unwrap()),
            )
        };
        let keydown = move |event: &KeyEvent| match event.key.as_ref() {
            "Home" | "End" | "ArrowUp" | "ArrowDown" => navigate(event.key.as_ref()),
            "Tab" if open.get_untracked() => {
                popup
                    .anchor
                    .focus_past(popup.target, !event.modifiers.shift);
                open.set(false)
            }
            _ => {}
        };
        let point = signal(None);
        let show = move |position| {
            popup.anchor.focus();
            point.set(Some(position));
            navigate("Home");
        };
        let trigger = view()
            .element_ref(&popup.anchor)
            .min_h(|| px(Size::Md.height()))
            .justify_center()
            .focusable(!self.disabled)
            .disabled(self.disabled)
            .role(AccessibilityRole::Button)
            .label(self.label.clone())
            .accessibility_state(move || AccessibilityState {
                disabled: self.disabled,
                expanded: Some(open.get()),
                ..Default::default()
            })
            .focus_visible(|s| {
                s.outline(px(2.))
                    .outline_offset(px(2.))
                    .outline_color(paint(FOCUS))
            })
            .on_context_menu(move |e: &nsh_core::ContextMenuEvent| show(e.page_position))
            .on_long_press(move |e: &nsh_core::PressEvent| show(e.page_position))
            .on_press(move |event: &nsh_core::PressEvent| {
                if event.clicks == 0 {
                    point.set(None);
                    navigate("Home")
                }
            })
            .child(text(self.label.clone()).text_color(paint(FOREGROUND)));
        let group = element_ref();
        group.on_focus_out(move || {
            open.try_set(false);
        });
        view()
            .element_ref(&group)
            .child(trigger)
            .child(dynamic(move || {
                open.get().then(|| {
                    let first = stored(true);
                    let mut menu = panel()
                        .role(AccessibilityRole::Menu)
                        .label(self.label.clone())
                        .w(|| px(window().width.0.clamp(16., 160.) - 16.))
                        .p(px(4.0))
                        .capture_keys(keys())
                        .on_key_down(keydown)
                        .on_layout(move |_: &Bounds<Points>| {
                            if first.replace(false)
                                && let Some(Some(r)) = refs.get().get(active.get())
                            {
                                r.focus()
                            }
                        });
                    for (i, item) in self.items.iter().enumerate() {
                        let disabled = item.disabled;
                        let value = item.value.clone();
                        let select = self.select.clone();
                        let mut row = view()
                            .role(AccessibilityRole::Menuitem)
                            .label(item.label.clone())
                            .focusable(!disabled)
                            .disabled(disabled)
                            .accessibility_state(AccessibilityState {
                                disabled,
                                ..Default::default()
                            })
                            .min_h(|| px(Size::Md.height()))
                            .justify_center()
                            .px(px(12.0))
                            .py(px(6.0))
                            .rounded(px(radius::MD))
                            .child(text(item.label.clone()).text_color(paint(if disabled {
                                FOREGROUND_SECONDARY
                            } else {
                                FOREGROUND
                            })));
                        if let Some(r) = refs.with(|r| r[i]) {
                            row = row
                                .element_ref(&r)
                                .cursor(nsh_core::Cursor::Pointer)
                                .hover(|s| s.bg(paint(SURFACE_HOVER)))
                                .focus_visible(|s| {
                                    s.bg(paint(SURFACE_HOVER))
                                        .outline(px(2.0))
                                        .outline_offset(px(-2.0))
                                        .outline_color(paint(FOCUS))
                                })
                                .on_focus(move || {
                                    active.replace(i);
                                })
                                .on_press(move || {
                                    popup.close.close();
                                    select(value.clone())
                                });
                        }
                        menu = menu.child(row);
                    }
                    let room = signal(untracked(|| window().height.0));
                    let layer = match point.get() {
                        Some(p) => overlay().anchor_point(move || p),
                        None => overlay().anchor(&popup.anchor),
                    };
                    layer
                        .align(Align::Start)
                        .margin(px(8.))
                        .on_position(move |p: &OverlayPosition| room.set(p.available.height.0))
                        .on_press_outside(move |_: &Point<Points>| open.set(false))
                        .on_cancel(move || popup.close.close())
                        .child(
                            scroll()
                                .max_h(move || px(room.get()))
                                .child(menu.element_ref(&popup.target)),
                        )
                })
            }))
            .into_element()
    }
}
