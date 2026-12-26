use crate::i18n::t;
use crate::navigation::{caption, control};
use crate::{paint, styles::color::*};
use nsh_core::AccessibilityCurrent as Current;
use nsh_core::prelude::*;
use puniyu_styles::spacing;

pub struct Breadcrumb {
    items: Vec<String>,
    label: Reactive<SharedString>,
    separator: String,
    depth: Option<Signal<usize>>,
}
pub fn breadcrumb(items: impl IntoIterator<Item = impl Into<String>>) -> Breadcrumb {
    Breadcrumb {
        items: items.into_iter().map(Into::into).collect(),
        label: (|| t("navigation.breadcrumb")).into_reactive(),
        separator: "/".into(),
        depth: None,
    }
}
impl Breadcrumb {
    pub fn depth(mut self, v: Signal<usize>) -> Self {
        self.depth = Some(v);
        self
    }
    pub fn label(mut self, v: impl Into<String>) -> Self {
        self.label = v.into().into_reactive();
        self
    }
    pub fn separator(mut self, v: impl Into<String>) -> Self {
        self.separator = v.into();
        self
    }
}
impl IntoElement for Breadcrumb {
    fn into_element(self) -> AnyElement {
        let mut root = view()
            .role(AccessibilityRole::Navigation)
            .label(self.label)
            .flex_row()
            .flex_wrap()
            .items_center()
            .p(px(spacing::XS));
        let len = self.items.len();
        let depth = self.depth;
        for (i, label) in self.items.into_iter().enumerate() {
            let sep = self.separator.clone();
            root = root.child(when(
                move || depth.is_none_or(|d| i < d.get()),
                move || {
                    let current = move || i + 1 == depth.map_or(len, |d| d.get().min(len));
                    let mut row = view().flex_row().items_center();
                    if i > 0 {
                        row = row.child(text(sep.clone()).text_color(paint(FOREGROUND_SECONDARY)))
                    }
                    let label = label.clone();
                    row.child(dynamic(move || {
                        if let Some(d) = depth
                            && !current()
                        {
                            control(label.clone(), false, false)
                                .on_press(move || d.set(i + 1))
                                .child(caption(label.clone(), false, || false))
                        } else {
                            view()
                                .px(px(spacing::SM))
                                .accessibility_state(AccessibilityState {
                                    current: current().then_some(Current::Page),
                                    ..Default::default()
                                })
                                .child(caption(label.clone(), false, current))
                        }
                    }))
                },
            ));
        }
        root.into_element()
    }
}
