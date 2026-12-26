use crate::select::{Mode, Picker};
use crate::{ChoiceControl, ChoiceOption};
use nsh_core::prelude::*;
use std::rc::Rc;

pub fn tree_select<T: Clone + PartialEq + 'static>(
    label: impl Into<String>,
    items: impl IntoIterator<Item = ChoiceOption<T>>,
    value: impl IntoReactive<Option<T>>,
) -> ChoiceControl<Option<T>> {
    let label = label.into();
    let items = items.into_iter().collect();
    let value = value.into_reactive();
    ChoiceControl::new(move |size, disabled, change| {
        Picker {
            label,
            items,
            mode: Mode::Tree,
            placeholder: String::new(),
            selected: computed(move || value.get().into_iter().collect()),
            pick: Rc::new(move |v| change(Some(v))),
            clear: None,
            edit: None,
        }
        .render(size, disabled)
    })
}
