use crate::{
    Size,
    overlay::{
        anchor::{Popup, trigger},
        panel,
    },
    paint,
    styles::{color::*, radius, spacing},
};
use nsh_core::prelude::*;
use std::rc::Rc;

use nsh_core::keymap::Keystroke;
pub struct DropdownItem {
    label: String,
    value: String,
    disabled: bool,
}
impl DropdownItem {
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
pub struct Dropdown {
    label: String,
    items: Vec<DropdownItem>,
    select: Rc<dyn Fn(String)>,
}
pub fn dropdown(
    label: impl Into<String>,
    items: impl IntoIterator<Item = DropdownItem>,
) -> Dropdown {
    Dropdown {
        label: label.into(),
        items: items.into_iter().collect(),
        select: Rc::new(|_| {}),
    }
}
impl Dropdown {
    pub fn on_select(mut self, f: impl Fn(String) + 'static) -> Self {
        self.select = Rc::new(f);
        self
    }
}
impl IntoElement for Dropdown {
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
        let keys = |menu: bool| {
            KeyCapture::keys(
                ["up", "down", "home", "end", "tab", "shift+tab"]
                    .into_iter()
                    .take(if menu { 6 } else { 4 })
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
        let width = signal(144.0f32);
        let trigger = trigger(self.label.clone(), Some(open))
            .capture_keys(keys(false))
            .on_key_down(keydown)
            .on_layout(move |b: &Bounds<Points>| width.set(b.size.width.0.max(144.0)))
            .on_press(move || {
                if open.get_untracked() {
                    open.set(false)
                } else {
                    navigate("Home")
                }
            });
        popup.render(trigger, move || {
            let first = stored(true);
            let mut menu = panel()
                .role(AccessibilityRole::Menu)
                .label(self.label.clone())
                .w(move || px(width.get()))
                .p(px(spacing::XS))
                .capture_keys(keys(true))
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
                    .px(px(spacing::MD))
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
                        .active(|s| s.bg(paint(SURFACE_ACTIVE)))
                        .focus_visible(|s| {
                            s.outline(px(2.0))
                                .outline_offset(px(2.0))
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
            menu
        })
    }
}
