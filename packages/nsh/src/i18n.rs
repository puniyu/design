use crate::button::{Button, reactive_button};
use nsh_core::{element::engine_id, prelude::*};
pub use puniyu_i18n::Locale;

#[derive(Clone)]
pub struct LocaleSource(Reactive<Locale>);

impl From<Locale> for LocaleSource {
    fn from(locale: Locale) -> Self {
        Self(Reactive::Static(locale))
    }
}

impl From<Signal<Locale>> for LocaleSource {
    fn from(locale: Signal<Locale>) -> Self {
        Self(locale.into_reactive())
    }
}

impl From<ReadSignal<Locale>> for LocaleSource {
    fn from(locale: ReadSignal<Locale>) -> Self {
        Self(locale.into_reactive())
    }
}

impl From<Memo<Locale>> for LocaleSource {
    fn from(locale: Memo<Locale>) -> Self {
        Self(locale.into_reactive())
    }
}

impl From<Reactive<Locale>> for LocaleSource {
    fn from(locale: Reactive<Locale>) -> Self {
        Self(locale)
    }
}

pub fn i18n<E: IntoElement>(
    locale: impl Into<LocaleSource>,
    children: impl Fn() -> E + 'static,
) -> AnyElement {
    let language = locale.into();
    dynamic(move || {
        provide_context(language.clone());
        untracked(|| children().into_element())
    })
}

pub(crate) fn locale() -> Locale {
    engine_id()
        .and_then(|_| use_context::<LocaleSource>())
        .map(|language| language.0.get())
        .unwrap_or_default()
}

pub(crate) fn t(key: &str) -> String {
    tr(key, &[])
}

pub(crate) fn tr(key: &str, params: &[(&str, &str)]) -> String {
    locale().t(key, params)
}

pub(crate) fn localized_button(key: &'static str) -> Button {
    reactive_button((move || t(key)).into_reactive())
}
