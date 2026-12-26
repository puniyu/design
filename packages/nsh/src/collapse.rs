use crate::NavigationItem;
use crate::navigation::{caption, control, toggle};
use crate::{paint, styles::color::*};
use nsh_core::prelude::*;
use puniyu_styles::spacing;

pub struct CollapseItem<T> {
    item: NavigationItem<T>,
    content: Box<dyn Fn() -> AnyElement>,
}
impl<T> CollapseItem<T> {
    pub fn new<E: IntoElement>(
        value: T,
        label: impl Into<String>,
        content: impl Fn() -> E + 'static,
    ) -> Self {
        Self {
            item: NavigationItem::new(value, label),
            content: Box::new(move || content().into_element()),
        }
    }
    pub fn disabled(mut self, v: bool) -> Self {
        self.item.disabled = v;
        self
    }
}
pub struct Collapse<T> {
    value: Signal<Vec<T>>,
    items: Vec<CollapseItem<T>>,
    multiple: bool,
}
pub fn collapse<T>(
    value: Signal<Vec<T>>,
    items: impl IntoIterator<Item = CollapseItem<T>>,
) -> Collapse<T> {
    Collapse {
        value,
        items: items.into_iter().collect(),
        multiple: false,
    }
}
impl<T> Collapse<T> {
    pub fn multiple(mut self, multiple: bool) -> Self {
        self.multiple = multiple;
        self
    }
}
impl<T: Clone + PartialEq + 'static> IntoElement for Collapse<T> {
    fn into_element(self) -> AnyElement {
        let mut root = view().p(px(spacing::XS));
        let Self {
            items,
            value,
            multiple,
        } = self;
        for CollapseItem { item, content } in items {
            let NavigationItem {
                label,
                value: v,
                disabled,
            } = item;
            let id = v.clone();
            let open = computed(move || {
                if multiple {
                    value.get().contains(&id)
                } else {
                    value.get().first() == Some(&id)
                }
            });
            root = root
                .child(
                    control(label.clone(), disabled, false)
                        .justify_between()
                        .gap(px(spacing::MD))
                        .accessibility_state(move || AccessibilityState {
                            disabled,
                            expanded: Some(open.get()),
                            ..Default::default()
                        })
                        .on_press(move || {
                            if !disabled {
                                toggle(value, &v, multiple)
                            }
                        })
                        .child(
                            text(label.clone())
                                .font_weight(FontWeight::SEMIBOLD)
                                .text_color(paint(if disabled {
                                    DISABLED_FOREGROUND
                                } else {
                                    FOREGROUND
                                })),
                        )
                        .child(caption(
                            move || if open.get() { "−" } else { "+" },
                            disabled,
                            || false,
                        )),
                )
                .child(when(open, move || {
                    view()
                        .role(AccessibilityRole::Region)
                        .label(label.clone())
                        .px(px(spacing::SM))
                        .py(px(spacing::MD))
                        .child(content())
                }))
                .child(view().h(px(1.)).bg(paint(BORDER)));
        }
        root.into_element()
    }
}
