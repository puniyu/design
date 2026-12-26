pub const CJK: &str = "Noto Sans SC";
pub const CJK_TC: &str = "Noto Sans TC";
pub const JA: &str = "Zen Maru Gothic";
pub const HEADING: &str = "Nunito";
pub const SANS: &str = "Nunito Sans";
pub const MONO: &str = "JetBrains Mono";
pub const LABEL_WEIGHT: u16 = 500;
pub const LABEL_SIZE: f32 = 14.0;
pub const LABEL_LINE_HEIGHT: f32 = 1.4;

#[derive(Clone, Copy, Debug, PartialEq)]
pub struct Typography {
    pub family: &'static str,
    pub weight: u16,
    pub size: f32,
    pub line_height: f32,
    pub tracking_em: f32,
}

const fn style(
    family: &'static str,
    weight: u16,
    size: f32,
    line_height: f32,
    tracking_em: f32,
) -> Typography {
    Typography {
        family,
        weight,
        size,
        line_height,
        tracking_em,
    }
}

pub const DISPLAY: Typography = style(HEADING, 600, 48.0, 1.15, -0.05);
pub const TITLE: Typography = style(HEADING, 600, 32.0, 1.25, -0.025);
pub const PAGE: Typography = style(HEADING, 600, 24.0, 1.35, -0.01);
pub const SECTION: Typography = style(HEADING, 600, 20.0, 1.4, 0.0);
pub const COMPONENT: Typography = style(HEADING, 600, 16.0, 1.5, 0.0);
pub const READING: Typography = style(SANS, 400, 16.0, 1.65, 0.0);
pub const BODY: Typography = style(SANS, 400, 14.0, 1.5, 0.0);
pub const COMPACT: Typography = style(SANS, 400, 13.0, 1.5, 0.0);
pub const LABEL: Typography = style(SANS, LABEL_WEIGHT, LABEL_SIZE, LABEL_LINE_HEIGHT, 0.0);
pub const SMALL_LABEL: Typography = style(SANS, 500, 12.0, 1.5, 0.0);
pub const CAPTION: Typography = style(SANS, 400, 12.0, 1.5, 0.0);
pub const CODE: Typography = style(MONO, 400, 13.0, 1.6, 0.0);
