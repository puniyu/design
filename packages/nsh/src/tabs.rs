use crate::NavigationItem;
use crate::i18n::t;
use crate::navigation::{caption, control, key};
use crate::{paint, styles::color::*};
use nsh_core::AccessibilityCurrent as Current;
use nsh_core::prelude::*;
use puniyu_styles::size;
use puniyu_styles::spacing;
use std::rc::Rc;

pub struct NavigationList<T> {
    label: Reactive<SharedString>,
    items: Vec<NavigationItem<T>>,
    value: Signal<T>,
    steps: bool,
    panel: Option<Box<dyn Fn(T) -> AnyElement>>,
}
pub fn tabs<T>(
    value: Signal<T>,
    items: impl IntoIterator<Item = NavigationItem<T>>,
) -> NavigationList<T> {
    new(value, items, false)
}

pub(crate) fn new<T>(
    value: Signal<T>,
    items: impl IntoIterator<Item = NavigationItem<T>>,
    steps: bool,
) -> NavigationList<T> {
    NavigationList {
        value,
        items: items.into_iter().collect(),
        steps,
        label: (move || {
            t(if steps {
                "navigation.steps"
            } else {
                "navigation.tabs"
            })
        })
        .into_reactive(),
        panel: None,
    }
}
impl<T> NavigationList<T> {
    pub fn label(mut self, label: impl Into<String>) -> Self {
        self.label = label.into().into_reactive();
        self
    }
    pub fn panel<E: IntoElement>(mut self, f: impl Fn(T) -> E + 'static) -> Self {
        self.panel = Some(Box::new(move |v| f(v).into_element()));
        self
    }
}
impl<T: Clone + PartialEq + 'static> IntoElement for NavigationList<T> {
    fn into_element(self) -> AnyElement {
        let Self {
            items,
            value,
            steps,
            label,
            panel,
        } = self;
        let enabled = Rc::new(
            items
                .iter()
                .enumerate()
                .filter(|(_, i)| !i.disabled)
                .map(|(n, i)| (n, i.value.clone(), element_ref()))
                .collect::<Vec<_>>(),
        );
        let items = Rc::new(items);
        let data = items.clone();
        let active = computed(move || {
            let v = value.get();
            data.iter()
                .position(|i| i.value == v && (steps || !i.disabled))
                .or_else(|| {
                    if steps {
                        None
                    } else {
                        data.iter().position(|i| !i.disabled)
                    }
                })
        });
        let mut row = view()
            .flex_row()
            .gap(px(if steps { spacing::SM } else { spacing::XS }))
            .p(px(spacing::XS))
            .label(label)
            .role(if steps {
                AccessibilityRole::List
            } else {
                AccessibilityRole::Tablist
            });
        for (i, item) in items.iter().enumerate() {
            let selected = move || active.get() == Some(i);
            let done = move || steps && active.get().is_some_and(|n| n > i);
            let disabled = item.disabled;
            let mut node = control(item.label.clone(), disabled, selected)
                .role(if steps {
                    AccessibilityRole::Button
                } else {
                    AccessibilityRole::Tab
                })
                .gap(px(spacing::SM))
                .accessibility_state(move || AccessibilityState {
                    disabled,
                    selected: !steps && selected(),
                    current: (steps && selected()).then_some(Current::Step),
                    ..Default::default()
                });
            if let Some(index) = enabled.iter().position(|x| x.0 == i) {
                let entries = enabled.clone();
                let v = item.value.clone();
                node = node
                    .element_ref(&entries[index].2)
                    .on_press(move || value.set(v.clone()))
                    .on_key_down(move |e: &KeyEvent| {
                        let len = entries.len();
                        let next = match key(e) {
                            "Home" => 0,
                            "End" => len - 1,
                            "ArrowLeft" => (index + len - 1) % len,
                            "ArrowRight" => (index + 1) % len,
                            "ArrowUp" if steps => (index + len - 1) % len,
                            "ArrowDown" if steps => (index + 1) % len,
                            _ => return,
                        };
                        value.set(entries[next].1.clone());
                        entries[next].2.focus();
                    });
            }
            if steps {
                let color = move || {
                    paint(if disabled {
                        DISABLED_FOREGROUND
                    } else if selected() {
                        ACCENT_FOREGROUND
                    } else if done() {
                        SUCCESS_FOREGROUND
                    } else {
                        FOREGROUND_SECONDARY
                    })
                };
                node = node
                    .min_h(px(size::TOUCH))
                    .px(px(spacing::MD))
                    .bg(move || {
                        paint(if disabled {
                            DISABLED_BACKGROUND
                        } else if selected() {
                            ACCENT_BACKGROUND
                        } else if done() {
                            SUCCESS_BACKGROUND
                        } else {
                            SURFACE
                        })
                    })
                    .child(
                        view()
                            .w(px(24.))
                            .h(px(24.))
                            .rounded(px(12.))
                            .border(px(1.))
                            .border_color(color)
                            .items_center()
                            .justify_center()
                            .child(
                                text(move || {
                                    if done() {
                                        "✓".into()
                                    } else {
                                        (i + 1).to_string()
                                    }
                                })
                                .text_color(color),
                            ),
                    )
                    .child(text(item.label.clone()).text_color(color));
            } else {
                node = node
                    .px(px(spacing::LG))
                    .border_b(px(2.))
                    .border_color(move || {
                        if selected() {
                            paint(ACCENT_FOREGROUND)
                        } else {
                            AdaptiveColor::TRANSPARENT
                        }
                    })
                    .child(caption(item.label.clone(), disabled, selected));
            }
            row = row.child(node);
        }
        let list = if steps {
            row.flex_wrap().into_element()
        } else {
            scroll()
                .horizontal()
                .border_b(px(1.))
                .border_color(paint(BORDER))
                .child(row)
                .into_element()
        };
        let mut root = view().gap(px(spacing::MD)).child(list);
        if let Some(panel) = panel {
            root = root.child(dynamic(move || {
                active.get().map(|i| {
                    view()
                        .role(AccessibilityRole::TabPanel)
                        .label(items[i].label.clone())
                        .focusable(true)
                        .focus_visible(|s| {
                            s.outline(px(2.))
                                .outline_offset(px(2.))
                                .outline_color(paint(FOCUS))
                        })
                        .child(panel(items[i].value.clone()))
                })
            }));
        }
        root.into_element()
    }
}
