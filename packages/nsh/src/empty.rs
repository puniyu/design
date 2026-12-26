use crate::feedback::{centered, with_actions};
use crate::i18n::t;
use nsh_core::prelude::*;
use puniyu_styles::spacing;
pub struct Empty {
    message: Option<String>,
    actions: Vec<AnyElement>,
}
pub fn empty() -> Empty {
    Empty {
        message: None,
        actions: vec![],
    }
}
impl Empty {
    pub fn message(mut self, message: impl Into<String>) -> Self {
        self.message = Some(message.into());
        self
    }
    pub fn action(mut self, action: impl IntoElement) -> Self {
        self.actions.push(action.into_element());
        self
    }
}
impl IntoElement for Empty {
    fn into_element(self) -> AnyElement {
        with_actions(
            centered().child(
                text(move || self.message.clone().unwrap_or_else(|| t("common.empty")))
                    .text_center(),
            ),
            self.actions,
            spacing::MD,
        )
        .into_element()
    }
}
