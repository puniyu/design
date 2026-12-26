use crate::{
    Size, Variant, date_picker,
    i18n::{locale, localized_button, t, tr},
    paint,
    styles::color::*,
};
use nsh_core::{LiveRegion, prelude::*};
use puniyu_styles::spacing;

pub struct DateRangePicker {
    start: Signal<String>,
    end: Signal<String>,
    start_label: Option<String>,
    end_label: Option<String>,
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
        start_label: None,
        end_label: None,
        size: Size::Md,
        disabled: false.into_reactive(),
        readonly: false.into_reactive(),
        min: "0001-01-01".into(),
        max: "9999-12-31".into(),
    }
}
impl DateRangePicker {
    pub fn start_label(mut self, value: impl Into<String>) -> Self {
        self.start_label = Some(value.into());
        self
    }
    pub fn end_label(mut self, value: impl Into<String>) -> Self {
        self.end_label = Some(value.into());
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
        let field = |label: Option<String>, key: &'static str, value| {
            let name = label.clone().unwrap_or_default();
            let label = move || label.clone().unwrap_or_else(|| t(key));
            view()
                .w(px(200.))
                .max_w_full()
                .flex_grow(1.)
                .gap(px(6.))
                .child(text(label).text_color(paint(FOREGROUND)))
                .child(
                    date_picker(value)
                        .label(name)
                        .localized_label(key)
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
            .gap(px(spacing::SM))
            .child(field(self.start_label, "date.start", start))
            .child(field(self.end_label, "date.end", end))
            .child(
                localized_button("common.clear")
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
                let display = |date: &str| {
                    let parts: Vec<_> = date.split('-').collect();
                    match parts.as_slice() {
                        [y, m, d] if locale().as_str() == "en-US" => format!("{m}/{d}/{y}"),
                        [y, m, d] => format!("{y}/{m}/{d}"),
                        _ => date.to_owned(),
                    }
                };
                tr(
                    "date.range",
                    &[("min", &display(&self.min)), ("max", &display(&self.max))],
                )
            } else if !b.is_empty() && a > b {
                t("date.order")
            } else {
                String::new()
            }
        };
        view()
            .w_full()
            .gap(px(spacing::SM))
            .child(fields)
            .child(
                text(message)
                    .accessibility_live_region(|| LiveRegion::Polite)
                    .text_color(paint(DANGER_FOREGROUND)),
            )
            .into_element()
    }
}
