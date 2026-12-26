use crate::{paint, spinner, styles::color::SURFACE};
use nsh_core::prelude::*;

pub struct Loading {
    child: AnyElement,
    active: Reactive<bool>,
    label: String,
}
pub fn loading(child: impl IntoElement) -> Loading {
    Loading {
        child: child.into_element(),
        active: true.into_reactive(),
        label: "加载中".into(),
    }
}
impl Loading {
    pub fn active(mut self, active: impl IntoReactive<bool>) -> Self {
        self.active = active.into_reactive();
        self
    }
    pub fn label(mut self, label: impl Into<String>) -> Self {
        self.label = label.into();
        self
    }
}
impl IntoElement for Loading {
    fn into_element(self) -> AnyElement {
        let active = self.active;
        let label = self.label;
        view()
            .child(view().disabled(active.clone()).child(self.child))
            .child(dynamic(move || {
                active.get().then(|| {
                    view()
                        .absolute()
                        .top(px(0.))
                        .bottom(px(0.))
                        .left(px(0.))
                        .right(px(0.))
                        .bg(paint(SURFACE))
                        .items_center()
                        .justify_center()
                        .child(spinner().label(label.clone()))
                })
            }))
            .into_element()
    }
}
