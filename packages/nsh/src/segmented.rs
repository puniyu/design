use crate::{ChoiceControl, ChoiceOption};
use crate::{radio::group::group, toggle::Kind};
use nsh_core::prelude::*;
pub fn segmented<T: Clone + PartialEq + 'static>(
    label: impl Into<String>,
    items: impl IntoIterator<Item = ChoiceOption<T>>,
    value: impl IntoReactive<T>,
) -> ChoiceControl<T> {
    group(
        label.into(),
        items.into_iter().collect(),
        value.into_reactive(),
        Kind::Segment,
    )
}
