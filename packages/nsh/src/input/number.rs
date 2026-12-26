use super::{InputType, field_options, input, stepper};
use crate::Size;
use nsh_core::prelude::*;

pub struct InputNumber {
    value: Signal<Option<f64>>,
    label: String,
    size: Size,
    disabled: Reactive<bool>,
    readonly: Reactive<bool>,
    min: f64,
    max: f64,
    step: f64,
}
pub fn input_number(value: Signal<Option<f64>>) -> InputNumber {
    InputNumber {
        value,
        label: String::new(),
        size: Size::Md,
        disabled: false.into_reactive(),
        readonly: false.into_reactive(),
        min: f64::MIN,
        max: f64::MAX,
        step: 1.,
    }
}
impl InputNumber {
    field_options!();
    pub fn min(mut self, v: f64) -> Self {
        self.min = v;
        self
    }
    pub fn max(mut self, v: f64) -> Self {
        self.max = v;
        self
    }
    pub fn step(mut self, v: f64) -> Self {
        if v > 0. && v.is_finite() {
            self.step = v
        }
        self
    }
    pub fn readonly(mut self, v: impl IntoReactive<bool>) -> Self {
        self.readonly = v.into_reactive();
        self
    }
}
impl IntoElement for InputNumber {
    fn into_element(self) -> AnyElement {
        let disabled = computed(move || self.disabled.get());
        let readonly = computed(move || self.readonly.get());
        let blocked = move || disabled.get() || readonly.get();
        let value = self.value;
        let min = self.min;
        let max = self.max.max(min);
        let display = move || value.get().map_or_else(String::new, |v| v.to_string());
        let draft = signal(display());
        let parse = |s: &str| s.parse::<f64>().ok().filter(|v| v.is_finite());
        effect(move || {
            let next = value.get();
            if parse(&draft.get_untracked()) != next {
                draft.set(display())
            }
        });
        let commit = move || {
            if !blocked() {
                value.set(value.get().map(|v| v.clamp(min, max)));
                draft.set(display())
            }
        };
        let field = input(draft)
            .kind(InputType::Decimal)
            .label(self.label)
            .size(self.size)
            .disabled(disabled)
            .readonly(readonly)
            .on_change(move |s| {
                value.set(parse(&s));
                draft.set(s)
            })
            .on_blur(commit)
            .on_submit(commit);
        stepper(field, blocked, move |d| {
            if !blocked() {
                let base = if min == f64::MIN { 0. } else { min };
                let steps = (value.get().unwrap_or_default() - base) / self.step;
                let index = if d > 0 {
                    (steps + 1e-10).floor() + 1.
                } else {
                    (steps - 1e-10).ceil() - 1.
                };
                let last = ((max - base) / self.step + 1e-10).floor();
                value.set(Some((base + index.min(last) * self.step).clamp(min, max)));
                draft.set(display())
            }
        })
    }
}
