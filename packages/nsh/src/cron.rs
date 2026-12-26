mod editor;
use crate::i18n::{localized_button, t, tr};
use crate::{
    Size, Variant, button, input,
    input::field_options,
    paint,
    styles::{color::*, font, spacing},
};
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
        label: String::new(),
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
    ("cron.second", 0, 59),
    ("cron.minute", 0, 59),
    ("cron.hour", 0, 23),
    ("cron.day", 1, 31),
    ("cron.month", 1, 12),
    ("cron.weekday", 0, 7),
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
        let count = if auto {
            t("cron.auto")
        } else {
            fields.len().to_string()
        };
        return Some(tr(
            "cron.count",
            &[("count", &count), ("actual", &parts.count().to_string())],
        ));
    }
    fields
        .iter()
        .zip(parts)
        .find_map(|(&(name, min, max), part)| {
            (!valid_field(part, min, max)).then(|| {
                tr(
                    "cron.invalid",
                    &[
                        ("name", &t(name)),
                        ("min", &min.to_string()),
                        ("max", &max.to_string()),
                        ("width", &(max - min + 1).to_string()),
                    ],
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
    let (start, end) = weekday.split_once('-').unwrap_or((weekday, weekday));
    let range = number(start).zip(number(end));
    let daily = *weekday == "*" || range.is_some_and(|(a, b)| b - a >= 6);
    if *day == "*" && *month == "*" {
        if daily && *hour == "*" {
            if *minute == "*"
                && let Some(sec) = seconds
            {
                if sec == "*" {
                    return t("cron.eachSecond");
                }
                if let Some(n) = sec.strip_prefix("*/").and_then(number) {
                    if n == 1 {
                        return t("cron.eachSecond");
                    }
                    return if 60 % n == 0 {
                        tr("cron.seconds", &[("n", &n.to_string())])
                    } else {
                        tr("cron.secondStep", &[("n", &n.to_string())])
                    };
                }
            }
            if seconds.is_none_or(|s| number(s) == Some(0)) {
                if *minute == "*" {
                    return t("cron.eachMinute");
                }
                if let Some(n) = minute.strip_prefix("*/").and_then(number) {
                    if n == 1 {
                        return t("cron.eachMinute");
                    }
                    return if 60 % n == 0 {
                        tr("cron.minutes", &[("n", &n.to_string())])
                    } else {
                        tr("cron.minuteStep", &[("n", &n.to_string())])
                    };
                }
                if number(minute) == Some(0) {
                    return t("cron.onHour");
                }
            }
        }
        let period = if daily {
            Some(t("cron.daily"))
        } else {
            range.map(|(a, b)| {
                let start = t(WEEKDAYS[a as usize]);
                if a == b {
                    tr("cron.weekly", &[("day", &start)])
                } else {
                    tr(
                        "cron.weeklyRange",
                        &[("start", &start), ("end", &t(WEEKDAYS[b as usize]))],
                    )
                }
            })
        };
        if let (Some(period), Some(h), Some(m)) = (period, number(hour), number(minute))
            && seconds.is_none_or(|s| number(s).is_some())
        {
            let mut time = format!("{h:02}:{m:02}");
            if let Some(s) = seconds.and_then(number) {
                time.push_str(&format!(":{s:02}"));
            }
            return tr("cron.at", &[("period", &period), ("time", &time)]);
        }
    }
    precision
        .fields()
        .iter()
        .zip(parts)
        .map(|((name, ..), token)| format!("{} {token}", t(name)))
        .collect::<Vec<_>>()
        .join(" · ")
}

const WEEKDAYS: [&str; 8] = [
    "cron.sun", "cron.mon", "cron.tue", "cron.wed", "cron.thu", "cron.fri", "cron.sat", "cron.sun",
];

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
                .map(|(name, min, max)| format!("{} {min}–{max}", t(name)))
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
        let field = input(value).label(self.label).localized_label("cron.label");
        let label = computed(field.label_text());
        let edit = move || tr("cron.edit", &[("name", &label.get())]);
        let trigger = crate::button::icon_control(
            size,
            edit,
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
                let mut presets = view().flex_row().flex_wrap().gap(px(spacing::SM));
                for (label, expr) in [
                    ("cron.five", "*/5 * * * *"),
                    ("cron.hourly", "0 * * * *"),
                    ("cron.nine", "0 9 * * *"),
                    ("cron.workdays", "0 9 * * 1-5"),
                ] {
                    presets = presets.child(
                        localized_button(label)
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
                    .label(edit)
                    .w(px(440.))
                    .max_w(|| px((window().width.0 - 16.).max(0.)))
                    .p(px(spacing::MD))
                    .gap(px(spacing::SM))
                    .on_layout(move |_: &Bounds<Points>| {
                        if first.replace(false) {
                            popup.anchor.focus_past(None, true);
                        }
                    })
                    .child(
                        text(move || hint.get())
                            .text_size(px(font::CAPTION.size))
                            .text_color(paint(FOREGROUND_SECONDARY)),
                    )
                    .child(dynamic(move || {
                        let p = precision.get();
                        let raw = value.get();
                        let parts: Vec<_> = raw.split_whitespace().collect();
                        let mismatch = parts.len() != p.fields().len();
                        let mut row = editor::row().items_center().child(crate::badge(match p {
                            CronPrecision::Minute => t("cron.minutePrecision"),
                            CronPrecision::Second => t("cron.secondPrecision"),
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
                                button(format!("{} {short}", t(name)))
                                    .aria_label(tr(
                                        "cron.edit",
                                        &[("name", &format!("{} {token}", t(name)))],
                                    ))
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
                        field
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
                        .text_size(px(font::CAPTION.size))
                        .text_color(paint(DANGER_FOREGROUND))
                })
            }))
            .into_element()
    }
}
