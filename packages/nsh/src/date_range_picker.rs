use crate::{Size, Variant, button, date_picker, paint, styles::color::*};
use nsh_core::{LiveRegion, prelude::*};

pub struct DateRangePicker {
    start: Signal<String>,
    end: Signal<String>,
    start_label: String,
    end_label: String,
    clear_label: String,
    size: Size,
    disabled: Reactive<bool>,
    readonly: Reactive<bool>,
    min: String,
    max: String,
}
pub fn date_range_picker(start: Signal<String>, end: Signal<String>) -> DateRangePicker {
    DateRangePicker {
        start,
        end,
        start_label: "开始日期".into(),
        end_label: "结束日期".into(),
        clear_label: "清空".into(),
        size: Size::Md,
        disabled: false.into_reactive(),
        readonly: false.into_reactive(),
        min: "0001-01-01".into(),
        max: "9999-12-31".into(),
    }
}
impl DateRangePicker {
    pub fn start_label(mut self, value: impl Into<String>) -> Self {
        self.start_label = value.into();
        self
    }
    pub fn end_label(mut self, value: impl Into<String>) -> Self {
        self.end_label = value.into();
        self
    }
    pub fn clear_label(mut self, value: impl Into<String>) -> Self {
        self.clear_label = value.into();
        self
    }
    pub fn min(mut self, value: impl Into<String>) -> Self {
        self.min = value.into();
        self
    }
    pub fn max(mut self, value: impl Into<String>) -> Self {
        self.max = value.into();
        self
    }
    pub fn size(mut self, value: Size) -> Self {
        self.size = value;
        self
    }
    pub fn disabled(mut self, value: impl IntoReactive<bool>) -> Self {
        self.disabled = value.into_reactive();
        self
    }
    pub fn readonly(mut self, value: impl IntoReactive<bool>) -> Self {
        self.readonly = value.into_reactive();
        self
    }
}
impl IntoElement for DateRangePicker {
    fn into_element(self) -> AnyElement {
        let start = self.start;
        let end = self.end;
        let disabled = computed(move || self.disabled.get());
        let readonly = computed(move || self.readonly.get());
        let field = |label: String, value| {
            view()
                .w(px(200.))
                .max_w_full()
                .flex_grow(1.)
                .gap(px(6.))
                .child(text(label.clone()).text_color(paint(FOREGROUND)))
                .child(
                    date_picker(value)
                        .label(label)
                        .size(self.size)
                        .min(self.min.clone())
                        .max(self.max.clone())
                        .disabled(disabled)
                        .readonly(readonly),
                )
        };
        let fields = view()
            .w_full()
            .flex_row()
            .flex_wrap()
            .items_end()
            .gap(px(8.))
            .child(field(self.start_label, start))
            .child(field(self.end_label, end))
            .child(
                button(self.clear_label)
                    .size(self.size)
                    .variant(Variant::Secondary)
                    .disabled(move || {
                        disabled.get()
                            || readonly.get()
                            || (start.get().is_empty() && end.get().is_empty())
                    })
                    .on_press(move || {
                        start.set(String::new());
                        end.set(String::new());
                    }),
            );
        let message = move || {
            let a = start.get();
            let b = end.get();
            if self.min > self.max
                || [&a, &b]
                    .iter()
                    .any(|v| !v.is_empty() && (*v < &self.min || *v > &self.max))
            {
                format!("请选择 {} 至 {} 之间的日期", self.min, self.max)
            } else if !b.is_empty() && a > b {
                "结束日期不能早于开始日期".into()
            } else {
                String::new()
            }
        };
        view()
            .w_full()
            .gap(px(8.))
            .child(fields)
            .child(
                text(message)
                    .accessibility_live_region(|| LiveRegion::Polite)
                    .text_color(paint(DANGER_FOREGROUND)),
            )
            .into_element()
    }
}
