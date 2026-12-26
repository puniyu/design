use crate::Size;
use nsh_core::prelude::*;
use std::rc::Rc;
pub(crate) fn capture(keys: &[&str]) -> nsh_core::KeyCapture {
    nsh_core::KeyCapture::keys(
        keys.iter()
            .map(|k| nsh_core::keymap::Keystroke::parse_with(k, false).unwrap()),
    )
}
pub(crate) type Change<T> = Rc<dyn Fn(T)>;
type Render<T> = Box<dyn FnOnce(Size, Memo<bool>, Change<T>) -> AnyElement>;
pub struct ChoiceControl<T> {
    size: Size,
    disabled: Reactive<bool>,
    change: Change<T>,
    render: Render<T>,
}
impl<T: 'static> ChoiceControl<T> {
    pub(crate) fn new(
        render: impl FnOnce(Size, Memo<bool>, Change<T>) -> AnyElement + 'static,
    ) -> Self {
        Self {
            size: Size::Md,
            disabled: false.into_reactive(),
            change: Rc::new(|_| {}),
            render: Box::new(render),
        }
    }
    pub fn disabled(mut self, value: impl IntoReactive<bool>) -> Self {
        self.disabled = value.into_reactive();
        self
    }
    pub fn size(mut self, size: Size) -> Self {
        self.size = size;
        self
    }
    pub fn on_value_change(mut self, f: impl Fn(T) + 'static) -> Self {
        self.change = Rc::new(f);
        self
    }
}
impl<T: 'static> IntoElement for ChoiceControl<T> {
    fn into_element(self) -> AnyElement {
        (self.render)(
            self.size,
            computed(move || self.disabled.get()),
            self.change,
        )
    }
}

pub(crate) fn toggle<T: PartialEq>(mut values: Vec<T>, value: T) -> Vec<T> {
    if values.contains(&value) {
        values.retain(|v| *v != value)
    } else {
        values.push(value)
    }
    values
}
