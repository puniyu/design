use crate::messages::lookup;

#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub enum Locale {
    #[default]
    ZhCn,
    ZhTw,
    EnUs,
    JaJp,
}

impl Locale {
    pub fn from_tag(tag: &str) -> Self {
        let tag = tag.trim().to_ascii_lowercase();
        let mut parts = tag.split(['-', '_']);
        match parts.next() {
            Some("en") => Self::EnUs,
            Some("ja") => Self::JaJp,
            Some("zh") => {
                let mut locale = Self::ZhCn;
                for part in parts.take_while(|part| part.len() != 1) {
                    match part {
                        "hans" => return Self::ZhCn,
                        "hant" => return Self::ZhTw,
                        "hk" | "mo" | "tw" => locale = Self::ZhTw,
                        _ => {}
                    }
                }
                locale
            }
            _ => Self::ZhCn,
        }
    }

    pub const fn as_str(self) -> &'static str {
        match self {
            Self::ZhCn => "zh-CN",
            Self::ZhTw => "zh-TW",
            Self::EnUs => "en-US",
            Self::JaJp => "ja-JP",
        }
    }

    pub fn t(self, key: &str, params: &[(&str, &str)]) -> String {
        let Some(mut rest) = lookup(self.as_str(), key).or_else(|| lookup("zh-CN", key)) else {
            return key.to_owned();
        };
        if params.is_empty() {
            return rest.to_owned();
        }
        let mut result = String::with_capacity(rest.len());
        while let Some((prefix, tail)) = rest.split_once('{') {
            result.push_str(prefix);
            if let Some((name, after)) = tail.split_once('}')
                && !name.is_empty()
                && name.bytes().all(|b| b.is_ascii_alphanumeric() || b == b'_')
                && let Some((_, value)) = params.iter().find(|(param, _)| *param == name)
            {
                result.push_str(value);
                rest = after;
            } else {
                result.push('{');
                rest = tail;
            }
        }
        result.push_str(rest);
        result
    }
}
