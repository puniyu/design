use puniyu_styles::spacing;
mod item;
mod validation;

use crate::{Variant, i18n::localized_button};
pub use item::{FormItem, form_item};
use nsh_core::prelude::*;
use std::rc::Rc;
use validation::Validation;

enum SecondaryAction {
    Reset,
    ClearValidate,
}

pub struct Form {
    items: Vec<FormItem>,
    secondary: Option<SecondaryAction>,
    on_submit: Rc<dyn Fn()>,
    on_reset: Option<Rc<dyn Fn()>>,
}
pub fn form() -> Form {
    Form {
        items: Vec::new(),
        secondary: None,
        on_submit: Rc::new(|| {}),
        on_reset: None,
    }
}
impl Form {
    pub fn item(mut self, item: FormItem) -> Self {
        self.items.push(item);
        self
    }
    pub fn reset_button(mut self) -> Self {
        self.secondary = Some(SecondaryAction::Reset);
        self
    }
    pub fn clear_validate_button(mut self) -> Self {
        self.secondary = Some(SecondaryAction::ClearValidate);
        self
    }
    pub fn on_submit(mut self, f: impl Fn() + 'static) -> Self {
        self.on_submit = Rc::new(f);
        self
    }
    pub fn on_reset(mut self, f: impl Fn() + 'static) -> Self {
        self.on_reset = Some(Rc::new(f));
        self
    }
}

impl IntoElement for Form {
    fn into_element(self) -> AnyElement {
        let mut items = self.items;
        let validation = Rc::new(Validation::new(&mut items));
        let busy = validation.busy;
        let checks = validation.clone();
        let submit = Rc::new(move || checks.submit(self.on_submit.clone()));
        let mut node = view()
            .role(AccessibilityRole::Group)
            .w_full()
            .max_w(px(320.))
            .gap(px(spacing::MD));
        for mut item in items {
            let send = submit.clone();
            if item.field.rows.is_none() {
                let previous = item.field.submit.take();
                item.field = item.field.on_submit(move || {
                    if let Some(f) = &previous {
                        f()
                    }
                    send()
                })
            }
            node = node.child(item)
        }
        let mut actions = view().flex_row().flex_wrap().gap(px(spacing::SM)).child(
            localized_button("common.submit")
                .loading(busy)
                .on_press(move || submit()),
        );
        if let Some(action) = self.secondary {
            let (label, reset) = match action {
                SecondaryAction::Reset => ("common.reset", true),
                SecondaryAction::ClearValidate => ("form.clearValidation", false),
            };
            actions = actions.child(
                localized_button(label)
                    .variant(Variant::Secondary)
                    .on_press(move || {
                        validation.clear(reset);
                        if reset && let Some(f) = &self.on_reset {
                            f()
                        }
                    }),
            )
        }
        node.child(actions).into_element()
    }
}
