use super::{Mode, Picker, option::flatten, state::State};
use crate::{
    Size,
    choice::{Change, capture, toggle},
    i18n::{t, tr},
    paint,
    styles::{color::*, font, radius, spacing},
};
use nsh_core::{AccessibilityState, KeyEvent, element::input, prelude::*};
use std::rc::Rc;
impl<T: Clone + PartialEq + 'static> Picker<T> {
    pub(crate) fn render(self, size: Size, disabled: Memo<bool>) -> AnyElement {
        let mut entries = vec![];
        flatten(self.items, &mut entries, None, 0);
        let rows = Rc::new(entries);
        let mode = self.mode;
        let tree = mode == Mode::Tree;
        let auto = mode == Mode::Autocomplete;
        let searchable = matches!(mode, Mode::Search | Mode::Multiple | Mode::Autocomplete);
        let anchor = element_ref();
        let field = if searchable { element_ref() } else { anchor };
        let panel = element_ref();
        let selected = self.selected;
        let options = rows.clone();
        let entry_label = move |i: usize, name: &str| {
            if i == 0 && matches!(mode, Mode::Cascade(_)) {
                t("common.select")
            } else {
                name.to_owned()
            }
        };
        let display = computed(move || {
            let values = selected.get();
            options
                .iter()
                .enumerate()
                .filter(|(_, r)| values.contains(&r.value))
                .map(|(i, r)| entry_label(i, &r.label))
                .collect::<Vec<_>>()
                .join(&t("select.separator"))
        });
        let edit = self.edit.as_ref().map(|(text, _)| *text);

        let navigation = State::new(rows.clone(), selected, edit, auto, disabled);
        let State {
            open,
            query,
            active,
            expanded,
            visible,
            initial,
            ..
        } = navigation;
        let close = move || navigation.close();
        let show = move || navigation.show();
        let options = rows.clone();
        let pick: Change<usize> = Rc::new(move |i| {
            if !disabled.get() && !options[i].disabled {
                (self.pick)(options[i].value.clone());
                if mode == Mode::Multiple {
                    query.set(String::new());
                    active.set(Some(i))
                } else {
                    close()
                }
                if !searchable || mode == Mode::Multiple {
                    field.focus()
                }
            }
        });
        let options = rows.clone();
        let choose = pick.clone();

        let key =
            Rc::new(move |key: &str| navigation.navigate(key, &options, mode, choose.as_ref()));
        let showing = move || open.get() && (!auto || !visible.get().is_empty());
        let state = move || AccessibilityState {
            disabled: disabled.get(),
            expanded: Some(showing()),
            has_popup: true,
            ..Default::default()
        };
        let fg = move || {
            paint(if disabled.get() {
                DISABLED_FOREGROUND
            } else {
                FOREGROUND
            })
        };
        let raw_key = key.clone();
        let mut trigger = view()
            .element_ref(&anchor)
            .flex_row()
            .items_center()
            .min_h(move || px(size.height()))
            .w(px(240.))
            .max_w_full()
            .px(px(spacing::MD))
            .gap(px(spacing::SM))
            .rounded(px(radius::MD))
            .ring_inset()
            .ring(px(1.))
            .ring_color(paint(BORDER_CONTROL))
            .bg(move || {
                paint(if disabled.get() {
                    DISABLED_BACKGROUND
                } else {
                    SURFACE
                })
            })
            .hover(move |s| {
                s.ring_color(move || {
                    paint(if disabled.get() {
                        BORDER_CONTROL
                    } else {
                        FOREGROUND_SECONDARY
                    })
                })
            })
            .active(move |s| s.ring(move || px(if disabled.get() { 1. } else { 2. })))
            .on_key_down(move |e: &KeyEvent| {
                if !e.is_composing && (!e.repeat || e.key.starts_with("Arrow")) {
                    raw_key(e.key.as_ref())
                }
            });
        let label = computed(move || match mode {
            Mode::Cascade(level) => tr(
                "select.level",
                &[("label", &self.label), ("level", &level.to_string())],
            ),
            _ => self.label.clone(),
        });
        if searchable {
            let placeholder = self.placeholder;
            trigger = trigger.child(
                input()
                    .element_ref(&field)
                    .role(AccessibilityRole::Combobox)
                    .label(move || label.get())
                    .accessibility_state(state)
                    .disabled(disabled)
                    .flex_1()
                    .min_h(move || px(size.height()))
                    .text_size(px(font::LABEL_SIZE))
                    .text_color(fg)
                    .placeholder(move || {
                        if !auto && open.get() && !display.get().is_empty() {
                            display.get()
                        } else if auto {
                            t("common.search")
                        } else {
                            placeholder.to_owned()
                        }
                    })
                    .value(move || {
                        if let Some(edit) = edit {
                            edit.get()
                        } else if open.get() {
                            query.get()
                        } else {
                            display.get()
                        }
                    })
                    .on_focus(show)
                    .on_press(show)
                    .on_change(move |s: &str| {
                        if disabled.get() {
                            return;
                        }
                        show();
                        if let Some((_, change)) = &self.edit {
                            change(s.to_owned());
                            active.set(None)
                        } else {
                            query.set(s.to_owned());
                            active.set(initial.get())
                        }
                    })
                    .focus_visible(|s| {
                        s.outline(px(2.))
                            .outline_offset(px(2.))
                            .outline_color(paint(FOCUS))
                    }),
            );
        } else {
            trigger = trigger
                .capture_keys(capture(&[
                    "enter", "space", "up", "down", "left", "right", "home", "end",
                ]))
                .role(AccessibilityRole::Combobox)
                .label(move || label.get())
                .accessibility_state(state)
                .accessibility_value(move || {
                    Some(nsh_core::AccessibilityValue {
                        text: Some(display.get().into()),
                        ..Default::default()
                    })
                })
                .focusable(move || !disabled.get())
                .disabled(disabled)
                .focus_visible(|s| {
                    s.outline(px(2.))
                        .outline_offset(px(2.))
                        .outline_color(paint(FOCUS))
                })
                .on_press(move || if open.get() { close() } else { show() })
                .child(
                    text(move || {
                        if selected.get().is_empty() {
                            t("common.select")
                        } else {
                            display.get()
                        }
                    })
                    .flex_1()
                    .text_size(px(font::LABEL_SIZE))
                    .text_color(fg),
                );
        }
        if let Some(clear) = self.clear {
            trigger = trigger.child(when(
                move || !selected.get().is_empty(),
                move || {
                    let clear = clear.clone();
                    crate::button::icon_control(
                        size,
                        || t("common.clear"),
                        move || disabled.get(),
                        text("×").text_size(px(size.icon())).text_color(fg),
                    )
                    .on_press(move || {
                        if !disabled.get() {
                            clear();
                            close()
                        }
                    })
                },
            ))
        }
        if !auto {
            let arrow = text(move || if open.get() { "▴" } else { "▾" })
                .text_size(px(size.icon()))
                .text_color(fg);
            trigger = if searchable {
                trigger.child(
                    crate::button::icon_control(
                        size,
                        move || tr("select.expand", &[("label", &label.get())]),
                        move || disabled.get(),
                        arrow,
                    )
                    .on_press(move || {
                        if !disabled.get() {
                            field.focus();
                            show()
                        }
                    }),
                )
            } else {
                trigger.child(arrow)
            }
        }

        let popup = when(showing, move || {
            if searchable {
                for (stroke, name) in [
                    ("down", "ArrowDown"),
                    ("up", "ArrowUp"),
                    ("enter", "Enter"),
                    ("escape", "Escape"),
                ] {
                    let key = key.clone();
                    nsh_core::element::on_key_with(
                        stroke,
                        nsh_core::element::KeyOptions {
                            for_focus: true,
                            when: nsh_core::keymap::When::Always,
                            repeat: matches!(stroke, "up" | "down"),
                            ..Default::default()
                        },
                        move |_| key(name),
                    );
                }
            }
            effect(move || {
                if let Some(index) = active
                    .get()
                    .and_then(|i| visible.get().binary_search(&i).ok())
                {
                    let h = size.height();
                    panel.scroll_to_offset(px(((index + 1) as f32 * h + 8. - 280.).max(0.)), false);
                }
            });
            let rows = rows.clone();
            let pick = pick.clone();

            overlay()
                .anchor(&anchor)
                .offset(px(spacing::XS))
                .on_cancel(close)
                .on_press_outside(move |_: &nsh_core::Point<nsh_core::Points>| close())
                .child(
                    scroll()
                        .element_ref(&panel)
                        .w(px(240.))
                        .max_h(px(280.))
                        .bg(paint(SURFACE))
                        .rounded(px(radius::MD))
                        .ring(px(1.))
                        .ring_color(paint(BORDER))
                        .role(if tree {
                            AccessibilityRole::Tree
                        } else {
                            AccessibilityRole::Listbox
                        })
                        .label(move || label.get())
                        .child(dynamic(move || {
                            let mut list = view().p(px(spacing::XS));
                            let shown = visible.get();
                            if shown.is_empty() {
                                let key = if rows.is_empty() {
                                    "select.noOptions"
                                } else {
                                    "select.noMatch"
                                };
                                list = list.child(
                                    text(move || t(key))
                                        .role(AccessibilityRole::Status)
                                        .text_color(paint(FOREGROUND_SECONDARY)),
                                )
                            }
                            for &i in shown.iter() {
                                let item = &rows[i];
                                let name = item.label.clone();
                                let name = computed(move || entry_label(i, &name));
                                let pick = pick.clone();
                                let value = item.value.clone();
                                let checked = computed(move || {
                                    selected.with(|values| values.contains(&value))
                                });
                                let blocked = item.disabled;
                                let branch = item.branch;
                                let fill = move |hovered: bool, pressed: bool| {
                                    if blocked {
                                        AdaptiveColor::TRANSPARENT
                                    } else if pressed || (!hovered && active.get() == Some(i)) {
                                        paint(SURFACE_ACTIVE)
                                    } else if hovered {
                                        paint(SURFACE_HOVER)
                                    } else {
                                        AdaptiveColor::TRANSPARENT
                                    }
                                };
                                let mut row = view()
                                    .flex_row()
                                    .items_center()
                                    .pl(px(spacing::SM + item.depth as f32 * spacing::LG))
                                    .min_h(move || px(size.height()))
                                    .rounded(px(radius::SM))
                                    .bg(move || fill(false, false))
                                    .hover(move |s| s.bg(move || fill(true, false)))
                                    .active(move |s| s.bg(move || fill(false, true)))
                                    .role(if tree {
                                        AccessibilityRole::TreeItem
                                    } else {
                                        AccessibilityRole::Option
                                    })
                                    .label(move || name.get())
                                    .disabled(blocked)
                                    .on_press(move || pick(i))
                                    .accessibility_state(move || AccessibilityState {
                                        disabled: blocked,
                                        selected: checked.get(),
                                        expanded: branch
                                            .then(|| expanded.with(|indices| indices.contains(&i))),
                                        ..Default::default()
                                    });
                                if branch {
                                    row = row.child(
                                        crate::button::icon_control(
                                            size,
                                            move || {
                                                tr(
                                                    if expanded.with(|indices| indices.contains(&i))
                                                    {
                                                        "select.collapse"
                                                    } else {
                                                        "select.expand"
                                                    },
                                                    &[("label", &name.get())],
                                                )
                                            },
                                            move || blocked,
                                            text(move || {
                                                if expanded.with(|indices| indices.contains(&i)) {
                                                    "▾"
                                                } else {
                                                    "▸"
                                                }
                                            })
                                            .text_size(px(size.icon()))
                                            .text_color(paint(if blocked {
                                                DISABLED_FOREGROUND
                                            } else {
                                                FOREGROUND
                                            })),
                                        )
                                        .focusable(false)
                                        .on_press(
                                            move || {
                                                if !blocked {
                                                    expanded.set(toggle(expanded.get(), i));
                                                    active.set(Some(i))
                                                }
                                            },
                                        ),
                                    )
                                }
                                list = list.child(
                                    row.child(
                                        view()
                                            .flex_1()
                                            .min_h(move || px(size.height()))
                                            .justify_center()
                                            .child(
                                                text(move || {
                                                    format!(
                                                        "{}{}",
                                                        name.get(),
                                                        if checked.get() { " ✓" } else { "" }
                                                    )
                                                })
                                                .text_size(px(font::LABEL_SIZE))
                                                .text_color(paint(if blocked {
                                                    DISABLED_FOREGROUND
                                                } else {
                                                    FOREGROUND
                                                })),
                                            ),
                                    ),
                                )
                            }
                            list
                        })),
                )
        });
        view()
            .gap(px(spacing::XS))
            .child(
                text(move || label.get())
                    .text_size(px(font::LABEL_SIZE))
                    .text_color(paint(FOREGROUND)),
            )
            .child(trigger)
            .child(popup)
            .into_element()
    }
}
