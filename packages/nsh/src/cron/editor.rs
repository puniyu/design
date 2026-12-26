use super::{CronPrecision, WEEKDAYS, number, valid_field};
use crate::{
    ChoiceToggle, Size, Variant, checkbox,
    i18n::{localized_button, t, tr},
    input, paint,
    styles::{color::*, radius, spacing},
    toggle::Kind,
};
use nsh_core::{LiveRegion, prelude::*};
use std::collections::BTreeSet;

#[derive(Clone, Copy, PartialEq)]
enum Mode {
    Every,
    Single,
    Range,
    Step,
    Multiple,
}

pub(super) fn row() -> View {
    view().flex_row().flex_wrap().gap(px(spacing::SM))
}

fn entry(label: &'static str, value: Signal<String>) -> View {
    view()
        .w(px(92.))
        .gap(px(spacing::XS))
        .child(text(move || t(label)).text_color(paint(FOREGROUND_SECONDARY)))
        .child(input(value).size(Size::Sm).localized_label(label))
}

pub(super) fn panel(
    value: Signal<String>,
    raw: String,
    precision: CronPrecision,
    index: usize,
    active: Signal<Option<usize>>,
    locked: Memo<bool>,
    close: crate::OverlayClose,
) -> AnyElement {
    let (name, min, max) = precision.fields()[index];
    let token = raw.split_whitespace().nth(index).unwrap();
    let offset = token.as_ptr() as usize - raw.as_ptr() as usize;
    let end = offset + token.len();
    let valid = valid_field(token, min, max);
    let (base, stride) = token.split_once('/').unwrap_or((token, "1"));
    let range = base.split_once('-');
    let initial = if !valid {
        None
    } else if token == "*" {
        Some(Mode::Every)
    } else if number(token).is_some() {
        Some(Mode::Single)
    } else if token.split(',').all(|s| number(s).is_some()) {
        Some(Mode::Multiple)
    } else if token.contains(',') {
        None
    } else if token.contains('/') {
        Some(Mode::Step)
    } else {
        Some(Mode::Range)
    };
    let mode = signal(initial);
    let ranged = signal(initial == Some(Mode::Step) && range.is_some());
    let (first, last) = match (initial, range) {
        (Some(Mode::Single), _) => (token.to_owned(), max.to_string()),
        (Some(Mode::Range | Mode::Step), Some((a, b))) => (a.to_owned(), b.to_owned()),
        _ => (min.to_string(), max.to_string()),
    };
    let start = signal(first);
    let finish = signal(last);
    let step = signal(if initial == Some(Mode::Step) {
        stride.to_owned()
    } else {
        "1".into()
    });
    let selected = signal(if initial == Some(Mode::Multiple) {
        token.split(',').filter_map(number).collect::<BTreeSet<_>>()
    } else {
        BTreeSet::new()
    });
    let draft = computed(move || match mode.get() {
        None => String::new(),
        Some(Mode::Every) => "*".into(),
        Some(Mode::Single) => start.get(),
        Some(Mode::Range) => format!("{}-{}", start.get(), finish.get()),
        Some(Mode::Step) if ranged.get() => {
            format!("{}-{}/{}", start.get(), finish.get(), step.get())
        }
        Some(Mode::Step) => format!("*/{}", step.get()),
        Some(Mode::Multiple) => selected.with(|values| {
            values
                .iter()
                .map(u8::to_string)
                .collect::<Vec<_>>()
                .join(",")
        }),
    });
    let ready = computed(move || {
        let numeric = |v: Signal<String>| number(&v.get()).is_some();
        let complete = match mode.get() {
            None => false,
            Some(Mode::Single) => numeric(start),
            Some(Mode::Range) => numeric(start) && numeric(finish),
            Some(Mode::Step) => {
                numeric(step) && (!ranged.get() || (numeric(start) && numeric(finish)))
            }
            _ => true,
        };
        complete && valid_field(&draft.get(), min, max)
    });
    let mut modes = row();
    for (label, kind) in [
        ("cron.every", Mode::Every),
        ("cron.single", Mode::Single),
        ("cron.range", Mode::Range),
        ("cron.interval", Mode::Step),
        ("cron.multiple", Mode::Multiple),
    ] {
        modes = modes.child(dynamic(move || {
            ChoiceToggle::new(Kind::Segment, t(label))
                .size(Size::Sm)
                .checked(move || mode.get() == Some(kind))
                .on_value_change(move |_| mode.set(Some(kind)))
        }));
    }
    let original = token.to_owned();
    view()
        .gap(px(spacing::SM))
        .p(px(spacing::MD))
        .rounded(px(radius::MD))
        .bg(paint(SURFACE_MUTED))
        .child(
            text(move || format!("{} · {min}–{max}", tr("cron.edit", &[("name", &t(name))])))
                .text_color(paint(FOREGROUND)),
        )
        .child(modes)
        .child(dynamic(move || match mode.get() {
            None => Some(
                text(tr("cron.original", &[("token", &original)]))
                    .text_color(paint(FOREGROUND_SECONDARY))
                    .into_element(),
            ),
            Some(Mode::Every) => None,
            Some(Mode::Single) => Some(entry("cron.value", start).into_element()),
            Some(Mode::Range) => Some(
                row()
                    .child(entry("cron.start", start))
                    .child(entry("cron.end", finish))
                    .into_element(),
            ),
            Some(Mode::Step) => Some(
                view()
                    .gap(px(spacing::SM))
                    .child(dynamic(move || {
                        checkbox(t("cron.bounded"))
                            .size(Size::Sm)
                            .checked(ranged)
                            .on_value_change(move |v| ranged.set(v))
                    }))
                    .child(
                        row()
                            .child(entry("cron.step", step))
                            .child(when(ranged, move || {
                                row()
                                    .child(entry("cron.start", start))
                                    .child(entry("cron.end", finish))
                            })),
                    )
                    .into_element(),
            ),
            Some(Mode::Multiple) => {
                let mut items = row();
                for n in min..=max {
                    let label = if name == "cron.weekday" {
                        format!("{n} {}", t(WEEKDAYS[n as usize]))
                    } else {
                        n.to_string()
                    };
                    items = items.child(
                        view()
                            .px(px(spacing::SM))
                            .rounded_full()
                            .bg(paint(SURFACE))
                            .child(
                                checkbox(label)
                                    .size(Size::Sm)
                                    .checked(move || selected.with(|s| s.contains(&n)))
                                    .on_value_change(move |checked| {
                                        selected.update(|s| {
                                            if checked {
                                                s.insert(n);
                                            } else {
                                                s.remove(&n);
                                            }
                                        })
                                    }),
                            ),
                    );
                }
                Some(items.into_element())
            }
        }))
        .child(
            text(move || {
                if ready.get() {
                    format!("{} · {} {}", t("cron.preview"), t(name), draft.get())
                } else {
                    match mode.get() {
                        None => t("cron.choose"),
                        Some(Mode::Multiple) => t("cron.required"),
                        Some(Mode::Step) => {
                            tr("cron.checkStep", &[("width", &(max - min + 1).to_string())])
                        }
                        _ => tr(
                            "cron.checkRange",
                            &[("min", &min.to_string()), ("max", &max.to_string())],
                        ),
                    }
                }
            })
            .accessibility_live_region(|| LiveRegion::Polite)
            .text_color(move || {
                paint(if ready.get() || mode.get().is_none() {
                    FOREGROUND
                } else {
                    DANGER_FOREGROUND
                })
            }),
        )
        .child(
            row()
                .child(
                    localized_button("common.apply")
                        .size(Size::Sm)
                        .disabled(move || locked.get() || !ready.get())
                        .on_press(move || {
                            if ready.get()
                                && !locked.get()
                                && active.get() == Some(index)
                                && value.with(|s| s == &raw)
                            {
                                let mut next = raw.clone();
                                next.replace_range(offset..end, &draft.get());
                                close.close();
                                if next != raw {
                                    value.set(next);
                                }
                            }
                        }),
                )
                .child(
                    localized_button("common.cancel")
                        .size(Size::Sm)
                        .variant(Variant::Secondary)
                        .on_press(move || close.close()),
                ),
        )
        .into_element()
}
