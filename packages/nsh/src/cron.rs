mod editor;
use crate::{Size, Variant, button, input, input::field_options, paint, styles::color::*};
use nsh_core::{LiveRegion, prelude::*};

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum CronPrecision {
    Minute,
    Second,
}

impl CronPrecision {
    fn fields(self) -> &'static [(&'static str, u8, u8)] {
        match self {
            Self::Minute => &FIELDS[1..],
            Self::Second => &FIELDS,
        }
    }
}

pub struct Cron {
    value: Signal<String>,
    precision: Option<CronPrecision>,
    label: String,
    size: Size,
    disabled: Reactive<bool>,
    readonly: Reactive<bool>,
}

pub fn cron(value: Signal<String>) -> Cron {
    Cron {
        value,
        precision: None,
        label: "Cron 表达式".into(),
        size: Size::Md,
        disabled: false.into_reactive(),
        readonly: false.into_reactive(),
    }
}

impl Cron {
    field_options!();

    pub fn precision(mut self, precision: CronPrecision) -> Self {
        self.precision = Some(precision);
        self
    }

    pub fn readonly(mut self, value: impl IntoReactive<bool>) -> Self {
        self.readonly = value.into_reactive();
        self
    }
}

const FIELDS: [(&str, u8, u8); 6] = [
    ("秒", 0, 59),
    ("分钟", 0, 59),
    ("小时", 0, 23),
    ("日", 1, 31),
    ("月", 1, 12),
    ("星期", 0, 7),
];

fn number(s: &str) -> Option<u8> {
    if !s.bytes().all(|b| b.is_ascii_digit()) {
        return None;
    }
    s.parse().ok()
}

fn valid_field(field: &str, min: u8, max: u8) -> bool {
    field.split(',').all(|part| {
        let base = match part.split_once('/') {
            Some((base, step))
                if number(step).is_some_and(|n| (1..=max - min + 1).contains(&n)) =>
            {
                base
            }
            Some(_) => return false,
            None => part,
        };
        if base == "*" {
            return field == part;
        }
        let value = |s| number(s).filter(|n| (min..=max).contains(n));
        if let Some((start, end)) = base.split_once('-') {
            matches!((value(start),value(end)), (Some(a),Some(b)) if a<=b)
        } else {
            base == part && value(base).is_some()
        }
    })
}

fn error(expression: &str, precision: CronPrecision, auto: bool) -> Option<String> {
    let fields = precision.fields();
    let parts = expression.split_whitespace();
    if parts.clone().count() != fields.len() {
        return Some(if auto {
            "需要 5 或 6 个字段".into()
        } else {
            format!("需要 {} 个字段", fields.len())
        });
    }
    fields
        .iter()
        .zip(parts)
        .find_map(|(&(name, min, max), part)| {
            (!valid_field(part, min, max)).then(|| {
                format!(
                    "{name}字段无效，请检查格式和范围 {min}–{max}，步长为 1–{}",
                    max - min + 1
                )
            })
        })
}

fn summary(expression: &str, precision: CronPrecision) -> String {
    let parts: Vec<_> = expression.split_whitespace().collect();
    let (seconds, rest) = parts.split_at(parts.len() - 5);
    let [minute, hour, day, month, weekday] = rest else {
        unreachable!()
    };
    let seconds = seconds.first().copied();
    let daily = matches!(*weekday, "*" | "0-7");
    if *day == "*" && *month == "*" {
        if daily && *hour == "*" {
            if *minute == "*"
                && let Some(sec) = seconds
            {
                if sec == "*" {
                    return "每秒".into();
                }
                if let Some(n) = sec.strip_prefix("*/").and_then(number) {
                    return if 60 % n == 0 {
                        format!("每 {n} 秒")
                    } else {
                        format!("每分钟从 0 秒起，步长 {n} 秒")
                    };
                }
            }
            if seconds.is_none_or(|s| number(s) == Some(0)) {
                if *minute == "*" {
                    return "每分钟".into();
                }
                if let Some(n) = minute.strip_prefix("*/").and_then(number) {
                    return if 60 % n == 0 {
                        format!("每 {n} 分钟")
                    } else {
                        format!("每小时从 0 分起，步长 {n} 分钟")
                    };
                }
                if number(minute) == Some(0) {
                    return "每小时整点".into();
                }
            }
        }
        let period = match *weekday {
            "*" | "0-7" => Some("每天".to_string()),
            "1-5" => Some("每周一至周五".to_string()),
            s => number(s).map(|n| format!("每周{}", WEEKDAYS[n as usize])),
        };
        if let (Some(period), Some(h), Some(m)) = (period, number(hour), number(minute)) {
            let time = format!("{period} {h:02}:{m:02}");
            if seconds.is_none() {
                return time;
            }
            if let Some(s) = seconds.and_then(number) {
                return format!("{time}:{s:02}");
            }
        }
    }
    precision
        .fields()
        .iter()
        .zip(parts)
        .map(|((name, ..), token)| format!("{name} {token}"))
        .collect::<Vec<_>>()
        .join(" · ")
}

const WEEKDAYS: [&str; 8] = ["日", "一", "二", "三", "四", "五", "六", "日"];

impl IntoElement for Cron {
    fn into_element(self) -> AnyElement {
        let value = self.value;
        let previous = std::cell::Cell::new(CronPrecision::Minute);
        let precision = computed(move || {
            self.precision.unwrap_or_else(|| {
                let current = value.with(|s| match s.split_whitespace().count() {
                    0 | 5 => CronPrecision::Minute,
                    6 => CronPrecision::Second,
                    _ => previous.get(),
                });
                previous.set(current);
                current
            })
        });
        let hint = computed(move || {
            precision
                .get()
                .fields()
                .iter()
                .map(|(name, min, max)| format!("{name} {min}–{max}"))
                .collect::<Vec<_>>()
                .join(" · ")
        });
        let message =
            computed(move || error(&value.get(), precision.get(), self.precision.is_none()));
        let disabled = computed(move || self.disabled.get());
        let readonly = computed(move || self.readonly.get());
        let locked = computed(move || disabled.get() || readonly.get());
        let popup = crate::overlay::anchor::Popup::new();
        effect(move || {
            value.with(|_| ());
            locked.get();
            if popup.open.get_untracked() {
                popup.close.close();
            }
        });
        let size = self.size;
        let description = element_ref();
        let trigger = crate::button::icon_control(
            size,
            format!("编辑{}", self.label),
            move || locked.get(),
            view()
                .opacity(move || if locked.get() { 0.45_f32 } else { 1. })
                .child(
                    crate::icon("clock")
                        .size(size)
                        .path("M22 12A10 10 0 1 1 2 12A10 10 0 1 1 22 12M12 6V12L16 14"),
                ),
        )
        .accessibility_state(move || AccessibilityState {
            expanded: Some(popup.open.get()),
            disabled: locked.get(),
            ..Default::default()
        })
        .on_press(move || {
            if popup.open.get() {
                popup.close.close();
            } else if !locked.get() {
                popup.open.set(true);
            }
        });
        let control = popup.render_with_outside(
            trigger,
            move || popup.close.close(),
            move || {
                let active = signal(None);
                let first = stored(true);
                let mut presets = view().flex_row().flex_wrap().gap(px(8.));
                for (label, expr) in [
                    ("每5分钟", "*/5 * * * *"),
                    ("每小时", "0 * * * *"),
                    ("每天9点", "0 9 * * *"),
                    ("工作日9点", "0 9 * * 1-5"),
                ] {
                    presets = presets.child(
                        button(label)
                            .variant(Variant::Secondary)
                            .size(Size::Sm)
                            .disabled(locked)
                            .on_press(move || {
                                if locked.get() || !popup.open.get() {
                                    return;
                                }
                                popup.close.close();
                                value.set(match precision.get() {
                                    CronPrecision::Minute => expr.to_owned(),
                                    CronPrecision::Second => format!("0 {expr}"),
                                })
                            }),
                    );
                }
                crate::overlay::panel()
                    .role(AccessibilityRole::Dialog)
                    .label("编辑 Cron 表达式")
                    .w(px(440.))
                    .max_w(|| px((window().width.0 - 16.).max(0.)))
                    .p(px(12.))
                    .gap(px(8.))
                    .on_layout(move |_: &Bounds<Points>| {
                        if first.replace(false) {
                            popup.anchor.focus_past(None, true);
                        }
                    })
                    .child(
                        text(move || hint.get())
                            .text_size(px(12.))
                            .text_color(paint(FOREGROUND_SECONDARY)),
                    )
                    .child(dynamic(move || {
                        let p = precision.get();
                        let raw = value.get();
                        let parts: Vec<_> = raw.split_whitespace().collect();
                        let mismatch = parts.len() != p.fields().len();
                        let mut row = editor::row().items_center().child(crate::badge(match p {
                            CronPrecision::Minute => "分钟级",
                            CronPrecision::Second => "秒级",
                        }));
                        for (i, (name, min, max)) in p.fields().iter().enumerate() {
                            let token = parts.get(i).copied().unwrap_or("—");
                            let variant = if !mismatch && !valid_field(token, *min, *max) {
                                Variant::Danger
                            } else {
                                Variant::Secondary
                            };
                            let mut short = token.chars().take(14).collect::<String>();
                            if short.len() < token.len() {
                                short.push('…');
                            }
                            row = row.child(
                                button(format!("{name} {short}"))
                                    .aria_label(format!("编辑{name} {token}"))
                                    .size(Size::Sm)
                                    .variant(variant)
                                    .disabled(move || mismatch || locked.get())
                                    .on_press(move || active.set(Some(i))),
                            );
                        }
                        row
                    }))
                    .child(dynamic(move || {
                        let i = active.get()?;
                        let raw = value.get();
                        let p = precision.get();
                        if locked.get()
                            || i >= p.fields().len()
                            || raw.split_whitespace().count() != p.fields().len()
                        {
                            return None;
                        }
                        Some(editor::panel(value, raw, p, i, active, locked, popup.close))
                    }))
                    .child(dynamic(move || {
                        let p = precision.get();
                        let raw = value.get();
                        message
                            .get()
                            .is_none()
                            .then(|| text(summary(&raw, p)).text_color(paint(FOREGROUND)))
                    }))
                    .child(presets)
            },
        );
        view()
            .child(
                view()
                    .group()
                    .child(
                        input(value)
                            .label(self.label)
                            .size(size)
                            .disabled(disabled)
                            .readonly(readonly)
                            .invalid(move || message.get().is_some())
                            .described_by(description)
                            .render(true),
                    )
                    .child(view().absolute().top(px(0.)).right(px(0.)).child(control)),
            )
            .child(dynamic(move || {
                message.get().map(|reason| {
                    text(reason)
                        .element_ref(&description)
                        .mt(px(6.))
                        .accessibility_live_region(|| LiveRegion::Polite)
                        .text_size(px(12.))
                        .text_color(paint(DANGER_FOREGROUND))
                })
            }))
            .into_element()
    }
}
