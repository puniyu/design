use crate::{Label, LabelVariant};
use nsh_core::prelude::*;
use puniyu_styles::{radius, spacing};

pub fn tag(text: impl Into<String>) -> Label {
    Label::new(text.into(), LabelVariant::Neutral, |frame, label| {
        frame
            .px(px(spacing::SM))
            .py(px(2.))
            .rounded(px(radius::SM))
            .child(label)
            .into_element()
    })
}
