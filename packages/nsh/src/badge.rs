use crate::{Label, LabelVariant};
use nsh_core::prelude::*;

pub fn badge(text: impl Into<String>) -> Label {
    Label::new(text.into(), LabelVariant::Accent, |frame, label| {
        frame
            .min_w(px(20.))
            .px(px(6.))
            .py(px(1.))
            .rounded_full()
            .child(label.text_center().tabular_nums())
            .into_element()
    })
}
