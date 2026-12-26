use crate::{
    Size,
    input::{field_options, input, stepper},
};
use nsh_core::prelude::*;

#[derive(Clone, Copy)]
enum Kind {
    Date,
    Time,
}
pub struct DatePicker {
    value: Signal<String>,
    label: String,
    label_key: &'static str,
    size: Size,
    disabled: Reactive<bool>,
    readonly: Reactive<bool>,
    kind: Kind,
    min: String,
    max: String,
    step: u32,
}
pub fn date_picker(value: Signal<String>) -> DatePicker {
    DatePicker {
        value,
        label: String::new(),
        label_key: "date.label",
        size: Size::Md,
        disabled: false.into_reactive(),
        readonly: false.into_reactive(),
        kind: Kind::Date,
        min: "0001-01-01".into(),
        max: "9999-12-31".into(),
        step: 1,
    }
}
impl DatePicker {
    pub(crate) fn time(value: Signal<String>) -> Self {
        DatePicker {
            kind: Kind::Time,
            label_key: "time.label",
            min: "00:00".into(),
            max: "23:59:59".into(),
            step: 60,
            ..date_picker(value)
        }
    }
    field_options!();
    pub(crate) fn localized_label(mut self, key: &'static str) -> Self {
        self.label_key = key;
        self
    }
    pub fn readonly(mut self, v: impl IntoReactive<bool>) -> Self {
        self.readonly = v.into_reactive();
        self
    }
    pub fn min(mut self, v: impl Into<String>) -> Self {
        self.min = v.into();
        self
    }
    pub fn max(mut self, v: impl Into<String>) -> Self {
        self.max = v.into();
        self
    }
    pub fn step(mut self, v: u32) -> Self {
        self.step = v.max(1);
        self
    }
}
fn year_start(year: i64) -> i64 {
    let n = year - 1;
    n * 365 + n / 4 - n / 100 + n / 400
}
fn months(year: i64) -> [i64; 12] {
    [
        31,
        year_start(year + 1) - year_start(year) - 337,
        31,
        30,
        31,
        30,
        31,
        31,
        30,
        31,
        30,
        31,
    ]
}
impl Kind {
    fn parse(self, s: &str) -> Option<i64> {
        let number = |part: &str| {
            part.bytes()
                .all(|v| v.is_ascii_digit())
                .then(|| part.parse::<i64>().ok())
                .flatten()
        };
        match self {
            Self::Date => {
                let mut parts = s.split('-');
                let y = parts.next()?;
                let m = parts.next()?;
                let d = parts.next()?;
                if y.len() != 4 || m.len() != 2 || d.len() != 2 || parts.next().is_some() {
                    return None;
                }
                let y = number(y)?;
                let m = number(m)?;
                let d = number(d)?;
                if y < 1 || !(1..=12).contains(&m) {
                    return None;
                }
                let lengths = months(y);
                let i = m as usize - 1;
                (1..=lengths[i])
                    .contains(&d)
                    .then(|| year_start(y) + lengths[..i].iter().sum::<i64>() + d - 1)
            }
            Self::Time => {
                let mut parts = s.split(':');
                let h = parts.next()?;
                let m = parts.next()?;
                let sec = parts.next().unwrap_or("00");
                if parts.next().is_some() || [h, m, sec].iter().any(|v| v.len() != 2) {
                    return None;
                }
                let (h, m, s) = (number(h)?, number(m)?, number(sec)?);
                (h < 24 && m < 60 && s < 60).then_some(h * 3600 + m * 60 + s)
            }
        }
    }
    fn format(self, n: i64, step: i64) -> String {
        match self {
            Self::Date => {
                let mut y = n / 365 + 1;
                while year_start(y) > n {
                    y -= 1
                }
                let mut day = n - year_start(y);
                let mut month = 1;
                for len in months(y) {
                    if day < len {
                        break;
                    }
                    day -= len;
                    month += 1
                }
                format!("{y:04}-{month:02}-{:02}", day + 1)
            }
            Self::Time => {
                let mut value = format!("{:02}:{:02}", n / 3600, n / 60 % 60);
                if step % 60 != 0 || n % 60 != 0 {
                    value.push_str(&format!(":{:02}", n % 60))
                }
                value
            }
        }
    }
}
impl IntoElement for DatePicker {
    fn into_element(self) -> AnyElement {
        let disabled = computed(move || self.disabled.get());
        let readonly = computed(move || self.readonly.get());
        let blocked = move || disabled.get() || readonly.get();
        let kind = self.kind;
        let step = i64::from(self.step);
        let value = self.value;
        let min = kind.parse(&self.min).unwrap_or(0);
        let max = kind
            .parse(&self.max)
            .unwrap_or(match kind {
                Kind::Date => year_start(10000) - 1,
                Kind::Time => 86399,
            })
            .max(min);
        let draft = signal(value.get_untracked());
        effect(move || draft.set(value.get()));
        let valid = move |s: &str| {
            s.is_empty()
                || kind
                    .parse(s)
                    .is_some_and(|v| v >= min && v <= max && (v - min) % step == 0)
        };
        let commit = move || {
            if !blocked() && !valid(&draft.get()) {
                draft.set(value.get())
            }
        };
        let field = input(draft)
            .size(self.size)
            .label(self.label)
            .localized_label(self.label_key)
            .disabled(disabled)
            .readonly(readonly)
            .placeholder(match kind {
                Kind::Date => "YYYY-MM-DD",
                Kind::Time => "HH:MM",
            })
            .invalid(move || !valid(&draft.get()))
            .on_change(move |s| {
                if valid(&s) {
                    value.set(s.clone())
                }
                draft.set(s)
            })
            .on_submit(commit)
            .on_blur(commit);
        stepper(field, blocked, move |d| {
            if !blocked() {
                let n = kind
                    .parse(&value.get())
                    .map_or(min, |v| v + step * i64::from(d))
                    .clamp(min, max);
                let next = kind.format(min + (n - min) / step * step, step);
                draft.set(next.clone());
                value.set(next)
            }
        })
    }
}
