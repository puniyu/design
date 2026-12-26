use super::validation::{FieldError, Validator};
use crate::{
    Input, paint,
    styles::{color::*, font},
};
use nsh_core::{LiveRegion, prelude::*};
use std::rc::Rc;

pub struct FormItem {
    pub(super) field: Input,
    pub(super) required: bool,
    help: String,
    pub(super) validator: Option<Validator>,
    pub(super) error: Signal<Option<FieldError>>,
    pub(super) target: ElementRef,
    pub(super) initial: String,
}
pub fn form_item(label: impl Into<String>, field: Input) -> FormItem {
    let initial = field.value.get_untracked();
    let target = field.target.unwrap_or_else(element_ref);
    FormItem {
        field: field.label(label),
        required: false,
        help: String::new(),
        validator: None,
        error: signal(None),
        target,
        initial,
    }
}
impl FormItem {
    pub fn required(mut self, v: bool) -> Self {
        self.required = v;
        self
    }
    pub fn help(mut self, v: impl Into<String>) -> Self {
        self.help = v.into();
        self
    }
    pub fn validator<F: Future<Output = Option<String>> + 'static>(
        mut self,
        f: impl Fn(String) -> F + 'static,
    ) -> Self {
        self.validator = Some(Rc::new(move |s| Box::pin(f(s))));
        self
    }
}
impl IntoElement for FormItem {
    fn into_element(self) -> AnyElement {
        let target = self.target;
        let description = element_ref();
        let error = self.error;
        let label = format!(
            "{}{}",
            self.field.label,
            if self.required { " *" } else { "" }
        );
        let help = self.help;
        let name = self.field.label.clone();
        let message = move || match error.get() {
            None => help.clone(),
            Some(FieldError::Required) => crate::i18n::tr("form.required", &[("label", &name)]),
            Some(FieldError::Custom(text)) => text,
        };
        let mut field = self.field;
        let invalid = field.invalid;
        field.invalid = (move || invalid.get() || error.get().is_some()).into_reactive();
        view()
            .gap(px(6.))
            .child(
                text(label.clone())
                    .text_size(px(font::LABEL_SIZE))
                    .text_color(paint(FOREGROUND))
                    .on_press(move || target.focus()),
            )
            .child(
                field
                    .label(label)
                    .element_ref(target)
                    .described_by(description),
            )
            .child(
                text(message)
                    .element_ref(&description)
                    .accessibility_live_region(|| LiveRegion::Polite)
                    .text_size(px(font::CAPTION.size))
                    .text_color(move || {
                        paint(if error.get().is_none() {
                            FOREGROUND_SECONDARY
                        } else {
                            DANGER_FOREGROUND
                        })
                    }),
            )
            .into_element()
    }
}
