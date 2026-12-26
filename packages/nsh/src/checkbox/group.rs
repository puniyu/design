use crate::{ChoiceControl, ChoiceOption};
use crate::{checkbox, choice::toggle};
use nsh_core::prelude::*;
use puniyu_styles::spacing;
pub fn checkbox_group<T: Clone + PartialEq + 'static>(
    label: impl Into<String>,
    items: impl IntoIterator<Item = ChoiceOption<T>>,
    value: impl IntoReactive<Vec<T>>,
) -> ChoiceControl<Vec<T>> {
    let label = label.into();
    let items: Vec<_> = items.into_iter().collect();
    let value = value.into_reactive();
    ChoiceControl::new(move |size, disabled, change| {
        let value = computed(move || value.get());
        let mut group = view()
            .role(AccessibilityRole::Group)
            .label(label)
            .flex_row()
            .flex_wrap()
            .gap(px(spacing::LG));
        for item in items {
            let key = item.value.clone();
            let change = change.clone();
            group = group.child(
                checkbox(item.label)
                    .size(size)
                    .disabled(move || disabled.get() || item.disabled)
                    .checked(move || value.get().contains(&key))
                    .on_value_change(move |_| change(toggle(value.get(), item.value.clone()))),
            )
        }
        group.into_element()
    })
}
