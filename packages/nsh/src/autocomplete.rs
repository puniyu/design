use crate::select::{Mode, Picker};
use crate::{ChoiceControl, ChoiceOption};
use nsh_core::prelude::*;

pub fn autocomplete(
    label: impl Into<String>,
    options: impl IntoIterator<Item = impl Into<String>>,
    value: impl IntoReactive<String>,
) -> ChoiceControl<String> {
    let label = label.into();
    let items = options
        .into_iter()
        .map(|s| {
            let s = s.into();
            ChoiceOption::new(s.clone(), s)
        })
        .collect();
    let value = value.into_reactive();
    ChoiceControl::new(move |size, disabled, change| {
        let text = computed(move || value.get());
        Picker {
            label,
            items,
            mode: Mode::Autocomplete,
            placeholder: String::new(),
            selected: computed(move || vec![text.get()]),
            pick: change.clone(),
            clear: None,
            edit: Some((text, change)),
        }
        .render(size, disabled)
    })
}
