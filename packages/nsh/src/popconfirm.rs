use crate::{Size, Variant, button, popover};
use nsh_core::prelude::*;
use std::rc::Rc;

pub struct Popconfirm {
    label: Reactive<SharedString>,
    title: Reactive<SharedString>,
    confirm: String,
    cancel: String,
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
        confirm: "确认".into(),
        cancel: "取消".into(),
        yes: Rc::new(|| {}),
        no: Rc::new(|| {}),
    }
}
impl Popconfirm {
    pub fn confirm_text(mut self, label: impl Into<String>) -> Self {
        self.confirm = label.into();
        self
    }
    pub fn cancel_text(mut self, label: impl Into<String>) -> Self {
        self.cancel = label.into();
        self
    }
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
        let mut popup =
            popover(self.label, move |close| {
                let yes = self.yes.clone();
                let no = self.no.clone();
                view()
                    .gap(px(16.0))
                    .child(text(self.title.clone()).font_weight(FontWeight::SEMIBOLD))
                    .child(
                        view()
                            .flex_row()
                            .justify_end()
                            .gap(px(8.0))
                            .child(
                                button(self.cancel.clone())
                                    .size(Size::Sm)
                                    .variant(Variant::Secondary)
                                    .on_press(move || {
                                        close.close();
                                        no()
                                    }),
                            )
                            .child(button(self.confirm.clone()).size(Size::Sm).on_press(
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
