import { locale } from '@/locale'
import type { Values } from './definePlayground'

export function nshString(value: string) {
  return '"' + value.replace(/["\\\p{Cc}]/gu, char => {
    if (char === '"' || char === '\\') return '\\' + char
    return '\\u{' + char.charCodeAt(0).toString(16) + '}'
  }) + '"'
}

function enumCase(value: string) {
  return value.replace(/(?:^|[-_\s]+)(\w)/g, (_, letter: string) => letter.toUpperCase())
}

export function nshTokens(values: Values, label: string) {
  const text = nshString(label)
  const tokens: Record<string, string> = { text, nshText: text }
  for (const [key, value] of Object.entries(values)) {
    const literal = typeof value === 'string' ? nshString(value) : String(value)
    const name = enumCase(String(value))
    tokens['nsh:' + key] = literal
    tokens['case:' + key] = name
    if (key === 'variant' || key === 'size') {
      tokens[key] = name
      tokens['nsh' + enumCase(key)] = name
    }
    if (key === 'loading' || key === 'disabled') tokens[key] = literal
  }
  return tokens
}

export function nshSnippets(source: string) {
  const [imports, ...lines] = source.split(/\r?\n/)
  const short = lines.join('\n').trim()
  const expression = short.replace(/^/gm, ' '.repeat(16))
  const language = enumCase(locale.value.toLowerCase())
  const full = `use nsh_core::{element::desktop::window as app_window, prelude::*};
#[cfg(target_os = "linux")]
use nsh_platform_linux as platform;
#[cfg(target_os = "macos")]
use nsh_platform_macos as platform;
#[cfg(target_os = "windows")]
use nsh_platform_windows as platform;
${imports}

#[component]
pub fn App() -> impl IntoElement {
    app_window().id("main").content(|| {
        let bg = ${imports?.includes('styles::color') ? 'color' : 'puniyu_design::styles::color'}::SURFACE;
        view()
            .flex_1()
            .items_center()
            .justify_center()
            .bg(AdaptiveColor::rgb(bg.light, bg.dark))
            .child(puniyu_design::i18n(puniyu_design::Locale::${language}, || {
${expression}
            }))
    })
}

fn main() -> impl std::process::Termination {
    platform::run_app(
        platform::AppSource::Rust(platform::Root::of::<App>()),
        platform::AppOptions {
            title: "Puniyu Design".to_owned(),
            #[cfg(any(target_os = "linux", target_os = "windows"))]
            app_id: "dev.puniyu.design".to_owned(),
            size: (800, 520),
            ..Default::default()
        },
    )
}`
  return { short, full }
}
