use crate::i18n::{t, tr};
use crate::navigation::control;
use crate::{paint, styles::color::*};
use nsh_core::AccessibilityCurrent as Current;
use nsh_core::prelude::*;
use puniyu_styles::spacing;

pub struct Pagination {
    value: Signal<usize>,
    total: Reactive<usize>,
    page_size: usize,
    disabled: Reactive<bool>,
    label: Reactive<SharedString>,
}
pub fn pagination(value: Signal<usize>, total: impl IntoReactive<usize>) -> Pagination {
    Pagination {
        value,
        total: total.into_reactive(),
        page_size: 10,
        disabled: Reactive::Static(false),
        label: (|| t("pagination.label")).into_reactive(),
    }
}
impl Pagination {
    pub fn page_size(mut self, size: usize) -> Self {
        self.page_size = size.max(1);
        self
    }
    pub fn disabled(mut self, value: impl IntoReactive<bool>) -> Self {
        self.disabled = value.into_reactive();
        self
    }
    pub fn label(mut self, label: impl Into<String>) -> Self {
        self.label = label.into().into_reactive();
        self
    }
}
impl IntoElement for Pagination {
    fn into_element(self) -> AnyElement {
        let page = self.value;
        let count = computed(move || self.total.get().div_ceil(self.page_size).max(1));
        let disabled = computed(move || self.disabled.get());
        effect(move || {
            let n = page.get();
            let valid = n.clamp(1, count.get());
            if n != valid {
                page.set(valid)
            }
        });
        let mut row = view()
            .flex_row()
            .flex_wrap()
            .gap(px(spacing::XS))
            .p(px(spacing::XS))
            .role(AccessibilityRole::Navigation)
            .label(self.label);
        for index in 0usize..7 {
            let number = move || {
                page.get()
                    .saturating_sub(2)
                    .min(count.get().saturating_sub(4))
                    .max(1)
                    + index.saturating_sub(1)
            };
            let selected = move || index != 0 && index != 6 && number() == page.get();
            let blocked = move || {
                disabled.get()
                    || index == 0 && page.get() <= 1
                    || index == 6 && page.get() >= count.get()
            };
            let name = move || match index {
                0 => t("common.previous"),
                6 => t("common.next"),
                _ => tr(
                    "pagination.page",
                    &[
                        ("page", &number().to_string()),
                        ("total", &count.get().to_string()),
                    ],
                ),
            };
            row = row.child(when(
                move || index == 6 || index <= count.get(),
                move || {
                    let target = if index == 0 || index == 6 {
                        crate::button::icon_control(
                            crate::Size::Md,
                            name,
                            blocked,
                            text(if index == 0 { "‹" } else { "›" })
                                .text_size(px(crate::Size::Md.icon()))
                                .text_color(move || {
                                    paint(if blocked() {
                                        DISABLED_FOREGROUND
                                    } else {
                                        FOREGROUND
                                    })
                                }),
                        )
                    } else {
                        control(name, blocked, selected).child(
                            text(move || number().to_string()).text_color(move || {
                                paint(if blocked() {
                                    DISABLED_FOREGROUND
                                } else if selected() {
                                    ACCENT_FOREGROUND
                                } else {
                                    FOREGROUND
                                })
                            }),
                        )
                    };
                    target
                        .accessibility_state(move || AccessibilityState {
                            disabled: blocked(),
                            current: selected().then_some(Current::Page),
                            ..Default::default()
                        })
                        .on_press(move || {
                            if !blocked() {
                                page.set(match index {
                                    0 => page.get() - 1,
                                    6 => page.get() + 1,
                                    _ => number(),
                                })
                            }
                        })
                },
            ));
        }
        row.into_element()
    }
}
