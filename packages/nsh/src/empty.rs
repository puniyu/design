use crate::feedback::{centered, with_actions};
use nsh_core::prelude::*;
pub struct Empty {
    message: String,
    actions: Vec<AnyElement>,
}
pub fn empty() -> Empty {
    Empty {
        message: "暂无数据".into(),
        actions: vec![],
    }
}
impl Empty {
    pub fn message(mut self, message: impl Into<String>) -> Self {
        self.message = message.into();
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
            centered().child(text(self.message).text_center()),
            self.actions,
            12.,
        )
        .into_element()
    }
}
