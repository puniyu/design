use crate::paint;
use nsh_core::prelude::*;
use puniyu_styles::{color::*, font, spacing};

pub struct Statistic {
    label: String,
    value: f64,
    precision: Option<usize>,
    locale: String,
    render: Option<Box<dyn FnOnce(String, f64) -> AnyElement>>,
}
pub fn statistic(label: impl Into<String>, value: f64) -> Statistic {
    Statistic {
        label: label.into(),
        value,
        precision: None,
        locale: String::new(),
        render: None,
    }
}
impl Statistic {
    pub fn precision(mut self, precision: usize) -> Self {
        self.precision = Some(precision.min(100));
        self
    }
    pub fn locale(mut self, locale: impl Into<String>) -> Self {
        self.locale = locale.into();
        self
    }
    pub fn render_value<E: IntoElement>(
        mut self,
        render: impl FnOnce(String, f64) -> E + 'static,
    ) -> Self {
        self.render = Some(Box::new(move |s, v| render(s, v).into_element()));
        self
    }
    pub fn formatted(&self) -> String {
        if self.value.is_nan() {
            return "NaN".into();
        }
        if self.value.is_infinite() {
            return if self.value.is_sign_negative() {
                "-∞"
            } else {
                "∞"
            }
            .into();
        }
        let digits = self.precision.unwrap_or(3);
        let raw = self.value.abs().to_string();
        let (whole, frac) = raw.split_once('.').unwrap_or((&raw, ""));
        let mut number =
            format!("{}{:0<digits$}", whole, &frac[..digits.min(frac.len())]).into_bytes();
        if frac.as_bytes().get(digits).is_some_and(|d| *d >= b'5') {
            let mut carry = true;
            for d in number.iter_mut().rev() {
                if *d == b'9' {
                    *d = b'0';
                } else {
                    *d += 1;
                    carry = false;
                    break;
                }
            }
            if carry {
                number.insert(0, b'1');
            }
        }
        let number = String::from_utf8(number).unwrap();
        let (whole, frac) = number.split_at(number.len() - digits);
        let frac = if self.precision.is_none() {
            frac.trim_end_matches('0')
        } else {
            frac
        };
        let locale = if self.locale.is_empty() {
            crate::i18n::locale().as_str()
        } else {
            &self.locale
        };
        let locale = locale.replace('_', "-").to_ascii_lowercase();
        let (language, region) = locale.split_once('-').unwrap_or((&locale, ""));
        let (group, decimal) = match (language, region) {
            ("de" | "it" | "en", "ch") => ('\'', '.'),
            ("de", "at")
            | ("fr", "ca")
            | ("pt", "pt")
            | ("ru" | "pl" | "cs" | "fi" | "sv" | "uk" | "nb", _) => ('\u{a0}', ','),
            ("es", "mx" | "us" | "pe") => (',', '.'),
            ("de" | "it" | "pt" | "nl" | "es" | "da" | "tr" | "id" | "vi", _) => ('.', ','),
            ("fr", _) => ('\u{202f}', ','),
            _ => (',', '.'),
        };
        let stride = if region == "in" || language == "hi" {
            2
        } else {
            3
        };
        let skip_group = whole.len() == 4
            && matches!(
                locale.as_str(),
                "it" | "it-it" | "it-ch" | "es" | "es-es" | "pt-pt" | "pl" | "pl-pl"
            );
        let mut out = String::new();
        if self.value.is_sign_negative() {
            out.push(if matches!(language, "sv" | "fi" | "nb") {
                '−'
            } else {
                '-'
            });
        }
        for (i, ch) in whole.chars().enumerate() {
            let remaining = whole.len() - i;
            if !skip_group && i > 0 && remaining >= 3 && (remaining - 3).is_multiple_of(stride) {
                out.push(group);
            }
            out.push(ch);
        }
        if !frac.is_empty() {
            out.push(decimal);
            out.push_str(frac);
        }
        out
    }
}
impl IntoElement for Statistic {
    fn into_element(mut self) -> AnyElement {
        let label = std::mem::take(&mut self.label);
        let value = if let Some(render) = self.render.take() {
            render(self.formatted(), self.value)
        } else {
            text(move || self.formatted()).into_element()
        };
        view()
            .role(AccessibilityRole::Group)
            .gap(px(spacing::XS))
            .child(
                text(label)
                    .text_size(px(font::LABEL_SIZE))
                    .line_height(px(font::LABEL_SIZE * font::LABEL_LINE_HEIGHT))
                    .font_weight(FontWeight::MEDIUM)
                    .text_color(paint(FOREGROUND_SECONDARY)),
            )
            .child(
                view()
                    .text_color(paint(FOREGROUND))
                    .text_size(px(font::PAGE.size))
                    .line_height(px(font::PAGE.size * font::PAGE.line_height))
                    .font_weight(FontWeight::SEMIBOLD)
                    .tabular_nums()
                    .child(value),
            )
            .into_element()
    }
}
