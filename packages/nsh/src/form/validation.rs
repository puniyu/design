use super::FormItem;
use nsh_core::prelude::*;
use std::{pin::Pin, rc::Rc};

pub(super) type Validator = Rc<dyn Fn(String) -> Pin<Box<dyn Future<Output = Option<String>>>>>;

#[derive(Clone, PartialEq)]
pub(super) enum FieldError {
    Required,
    Custom(String),
}

struct Rule {
    value: Signal<String>,
    initial: String,
    disabled: Memo<bool>,
    required: bool,
    validator: Option<Validator>,
    error: Signal<Option<FieldError>>,
    target: ElementRef,
}

pub(super) struct Validation {
    revision: Signal<u64>,
    pub(super) busy: Signal<bool>,
    rules: Rc<Vec<Rule>>,
}
impl Validation {
    pub(super) fn new(items: &mut [FormItem]) -> Self {
        let revision = signal(0u64);
        let busy = signal(false);
        let invalidate = move || {
            revision.update(|v| *v += 1);
            busy.set(false)
        };
        let mut rules = Vec::new();
        for item in items {
            let value = item.field.value;
            let error = item.error;
            let raw = std::mem::replace(&mut item.field.disabled, false.into_reactive());
            let disabled = computed(move || raw.get());
            item.field.disabled = disabled.into_reactive();
            effect(move || {
                value.get();
                disabled.get();
                invalidate();
                error.set(None)
            });
            rules.push(Rule {
                value,
                initial: item.initial.clone(),
                disabled,
                required: item.required,
                validator: item.validator.clone(),
                error,
                target: item.target,
            });
        }
        let rules = Rc::new(rules);
        Self {
            revision,
            busy,
            rules,
        }
    }
    pub(super) fn submit(&self, done: Rc<dyn Fn()>) {
        let revision = self.revision;
        let busy = self.busy;
        if busy.get() {
            return;
        }
        busy.set(true);
        let at = revision.get();
        let checks = self.rules.clone();
        spawn(async move {
            let mut first = None;
            for rule in checks.iter() {
                if revision.get() != at {
                    return;
                }
                if rule.disabled.get() {
                    continue;
                }
                let s = rule.value.get();
                let error = if rule.required && s.trim().is_empty() {
                    Some(FieldError::Required)
                } else if let Some(check) = &rule.validator {
                    check(s).await.map(FieldError::Custom)
                } else {
                    None
                };
                if revision.get() != at {
                    return;
                }
                if error.is_some() {
                    first.get_or_insert(rule.target);
                }
                rule.error.set(
                    error.filter(|e| !matches!(e, FieldError::Custom(text) if text.is_empty())),
                )
            }
            busy.set(false);
            if let Some(target) = first {
                target.focus()
            } else {
                done()
            }
        });
    }
    pub(super) fn clear(&self, reset: bool) {
        self.revision.update(|v| *v += 1);
        self.busy.set(false);
        for rule in self.rules.iter() {
            rule.error.set(None);
            if reset {
                rule.value.set(rule.initial.clone())
            }
        }
    }
}
