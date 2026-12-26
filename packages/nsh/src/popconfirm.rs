use crate::{Size, Variant, i18n::localized_button, popover};
use nsh_core::prelude::*;
use puniyu_styles::spacing;
use std::rc::Rc;

pub struct Popconfirm {
    label: Reactive<SharedString>,
    title: Reactive<SharedString>,
    yes: Rc<dyn Fn()>,
    no: Rc<dyn Fn()>,
}
pub fn popconfirm(
    label: impl IntoReactive<SharedString>,
    title: impl IntoReactive<SharedString>,
) -> Popconfirm {
    Popconfirm {
        label: label.into_reactive(),
        title: title.into_reactive(),
        yes: Rc::new(|| {}),
        no: Rc::new(|| {}),
    }
}
impl Popconfirm {
    pub fn on_confirm(mut self, f: impl Fn() + 'static) -> Self {
        self.yes = Rc::new(f);
        self
    }
    pub fn on_cancel(mut self, f: impl Fn() + 'static) -> Self {
        self.no = Rc::new(f);
        self
    }
}
impl IntoElement for Popconfirm {
    fn into_element(self) -> AnyElement {
        let title = self.title.clone();
        let mut popup = popover(self.label, move |close| {
            let yes = self.yes.clone();
            let no = self.no.clone();
            view()
                .gap(px(spacing::LG))
                .child(text(self.title.clone()).font_weight(FontWeight::SEMIBOLD))
                .child(
                    view()
                        .flex_row()
                        .justify_end()
                        .gap(px(spacing::SM))
                        .child(
                            localized_button("common.cancel")
                                .size(Size::Sm)
                                .variant(Variant::Secondary)
                                .on_press(move || {
                                    close.close();
                                    no()
                                }),
                        )
                        .child(localized_button("common.confirm").size(Size::Sm).on_press(
                            move || {
                                close.close();
                                yes()
                            },
                        )),
                )
        });
        popup.confirmation = true;
        popup.title = title;
        popup.into_element()
    }
}
