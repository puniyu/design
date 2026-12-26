use crate::{ChoiceControl, ChoiceOption};
use crate::{
    paint, radio,
    styles::{color::SURFACE_MUTED, radius},
    toggle::Kind,
};
use nsh_core::prelude::*;
use puniyu_styles::spacing;
use std::rc::Rc;
pub fn radio_group<T: Clone + PartialEq + 'static>(
    label: impl Into<String>,
    items: impl IntoIterator<Item = ChoiceOption<T>>,
    value: impl IntoReactive<T>,
) -> ChoiceControl<T> {
    group(
        label.into(),
        items.into_iter().collect(),
        value.into_reactive(),
        Kind::Radio,
    )
}
pub(crate) fn group<T: Clone + PartialEq + 'static>(
    label: String,
    items: Vec<ChoiceOption<T>>,
    value: Reactive<T>,
    kind: Kind,
) -> ChoiceControl<T> {
    ChoiceControl::new(move |size, disabled, change| {
        let value = computed(move || value.get());
        let mut group = view()
            .role(AccessibilityRole::Radiogroup)
            .label(label)
            .flex_row()
            .flex_wrap()
            .gap(px(spacing::LG));
        if kind == Kind::Segment {
            group = group
                .p(px(spacing::XS))
                .gap(px(spacing::XS))
                .rounded(px(radius::MD))
                .bg(paint(SURFACE_MUTED))
        }
        let targets = Rc::new(
            items
                .iter()
                .map(|i| (i.value.clone(), i.disabled, element_ref()))
                .collect::<Vec<_>>(),
        );
        for (index, item) in items.into_iter().enumerate() {
            let key = item.value.clone();
            let click = change.clone();
            let change = change.clone();
            let targets = targets.clone();
            let mut control = radio(item.label)
                .size(size)
                .disabled(move || disabled.get() || item.disabled)
                .checked(move || value.get() == key)
                .on_value_change(move |_| click(item.value.clone()));
            control.kind = kind;
            group = group.child(control.render(targets[index].2, move |event| {
                if disabled.get() || event.is_composing {
                    return;
                }
                let n = targets.len();
                let step = match event.key.as_ref() {
                    "ArrowUp" | "ArrowLeft" => n - 1,
                    "ArrowRight" | "ArrowDown" => 1,
                    _ => return,
                };
                for offset in 1..=n {
                    let (key, blocked, target) = &targets[(index + offset * step) % n];
                    if !blocked {
                        target.focus();
                        if value.get() != *key {
                            change(key.clone())
                        }
                        break;
                    }
                }
            }));
        }
        group.into_element()
    })
}
