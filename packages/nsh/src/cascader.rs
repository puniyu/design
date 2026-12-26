use crate::{ChoiceControl, ChoiceOption};
use crate::{Size, choice::Change, select};
use nsh_core::prelude::*;
use puniyu_styles::spacing;
pub fn cascader<T: Clone + PartialEq + 'static>(
    label: impl Into<String>,
    items: impl IntoIterator<Item = ChoiceOption<T>>,
    value: impl IntoReactive<Vec<T>>,
) -> ChoiceControl<Vec<T>> {
    let label = label.into();
    let items: Vec<_> = items.into_iter().collect();
    let value = value.into_reactive();
    ChoiceControl::new(move |size, disabled, change| {
        let path = computed(move || value.get());
        let levels = CascadeLevels {
            label,
            path,
            size,
            disabled,
            change,
        };
        view()
            .role(AccessibilityRole::Group)
            .label(levels.label.clone())
            .flex_row()
            .flex_wrap()
            .gap(px(spacing::SM))
            .child(levels.render(items, 0))
            .into_element()
    })
}
#[derive(Clone)]
struct CascadeLevels<T: 'static> {
    label: String,
    path: Memo<Vec<T>>,
    size: Size,
    disabled: Memo<bool>,
    change: Change<Vec<T>>,
}
impl<T: Clone + PartialEq + 'static> CascadeLevels<T> {
    fn render(self, items: Vec<ChoiceOption<T>>, index: usize) -> AnyElement {
        let path = self.path;
        let mut choices = vec![ChoiceOption::new(None, "")];
        choices.extend(items.iter().map(|o| {
            ChoiceOption::new(Some(o.value.clone()), o.label.clone()).disabled(o.disabled)
        }));
        let change = self.change.clone();
        let current = computed(move || path.get().get(index).cloned());
        view()
            .flex_row()
            .flex_wrap()
            .gap(px(spacing::SM))
            .child(
                select::single(
                    self.label.clone(),
                    choices,
                    current.into_reactive(),
                    select::Mode::Cascade(index + 1),
                    String::new(),
                )
                .disabled(self.disabled)
                .size(self.size)
                .on_value_change(move |v| {
                    let mut next = path.get();
                    next.truncate(index);
                    next.extend(v);
                    change(next)
                }),
            )
            .child(dynamic(move || {
                let selected = current.get();
                items
                    .iter()
                    .find(|o| Some(&o.value) == selected.as_ref() && !o.children.is_empty())
                    .map(|o| self.clone().render(o.children.clone(), index + 1))
            }))
            .into_element()
    }
}
