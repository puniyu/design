mod option;
mod popup;
mod state;
use crate::{
    ChoiceControl,
    choice::{Change, toggle},
};
use nsh_core::prelude::*;
pub use option::ChoiceOption;
use std::rc::Rc;

#[derive(Clone, Copy, PartialEq)]
pub(crate) enum Mode {
    Select,
    Cascade(usize),
    Search,
    Multiple,
    Tree,
    Autocomplete,
}
pub(crate) struct Picker<T> {
    pub(crate) placeholder: String,
    pub(crate) label: String,
    pub(crate) items: Vec<ChoiceOption<T>>,
    pub(crate) mode: Mode,
    pub(crate) selected: Memo<Vec<T>>,
    pub(crate) pick: Change<T>,
    pub(crate) clear: Option<Rc<dyn Fn()>>,
    pub(crate) edit: Option<(Memo<String>, Change<String>)>,
}

pub fn select<T: Clone + PartialEq + 'static>(
    label: impl Into<String>,
    items: impl IntoIterator<Item = ChoiceOption<T>>,
    value: impl IntoReactive<T>,
) -> ChoiceControl<T> {
    single(
        label.into(),
        items.into_iter().collect(),
        value.into_reactive(),
        Mode::Select,
        String::new(),
    )
}
pub fn searchable_select<T: Clone + PartialEq + 'static>(
    label: impl Into<String>,
    items: impl IntoIterator<Item = ChoiceOption<T>>,
    value: impl IntoReactive<T>,
    placeholder: impl Into<String>,
) -> ChoiceControl<T> {
    single(
        label.into(),
        items.into_iter().collect(),
        value.into_reactive(),
        Mode::Search,
        placeholder.into(),
    )
}
pub(crate) fn single<T: Clone + PartialEq + 'static>(
    label: String,
    items: Vec<ChoiceOption<T>>,
    value: Reactive<T>,
    mode: Mode,
    placeholder: String,
) -> ChoiceControl<T> {
    ChoiceControl::new(move |size, disabled, pick| {
        Picker {
            label,
            items,
            mode,
            placeholder,
            selected: computed(move || vec![value.get()]),
            pick,
            clear: None,
            edit: None,
        }
        .render(size, disabled)
    })
}
pub fn multiple_select<T: Clone + PartialEq + 'static>(
    label: impl Into<String>,
    items: impl IntoIterator<Item = ChoiceOption<T>>,
    value: impl IntoReactive<Vec<T>>,
    placeholder: impl Into<String>,
) -> ChoiceControl<Vec<T>> {
    let label = label.into();
    let items = items.into_iter().collect();
    let value = value.into_reactive();
    let placeholder = placeholder.into();
    ChoiceControl::new(move |size, disabled, change| {
        let selected = computed(move || value.get());
        let clear = change.clone();
        Picker {
            label,
            items,
            mode: Mode::Multiple,
            placeholder,
            selected,
            pick: Rc::new(move |v| change(toggle(selected.get(), v))),
            clear: Some(Rc::new(move || clear(vec![]))),
            edit: None,
        }
        .render(size, disabled)
    })
}
