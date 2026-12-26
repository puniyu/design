use crate::{NavigationItem, NavigationList};
use nsh_core::prelude::Signal;

pub fn steps<T>(
    value: Signal<T>,
    items: impl IntoIterator<Item = NavigationItem<T>>,
) -> NavigationList<T> {
    crate::tabs::new(value, items, true, "步骤".into())
}
