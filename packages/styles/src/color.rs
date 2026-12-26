pub use super::ColorPair;

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct Brand {
    pub primary: ColorPair,
    pub primary_foreground: ColorPair,
    pub primary_hover: ColorPair,
    pub primary_active: ColorPair,
    pub brand_subtle: ColorPair,
    pub brand_soft: ColorPair,
}

impl Default for Brand {
    fn default() -> Self {
        Self {
            primary: PRIMARY,
            primary_foreground: PRIMARY_FOREGROUND,
            primary_hover: PRIMARY_HOVER,
            primary_active: PRIMARY_ACTIVE,
            brand_subtle: BRAND_SUBTLE,
            brand_soft: BRAND_SOFT,
        }
    }
}

fn linear(channel: u32) -> f64 {
    let value = f64::from(channel & 255) / 255.0;
    if value <= 0.04045 {
        value / 12.92
    } else {
        ((value + 0.055) / 1.055).powf(2.4)
    }
}

impl Brand {
    pub fn from_primary(primary: u32) -> Self {
        assert!(primary <= 0xffffff);
        let luminance = 0.2126 * linear(primary >> 16)
            + 0.7152 * linear(primary >> 8)
            + 0.0722 * linear(primary);
        let light = (luminance + 0.05).powi(2) >= 0.0525;
        let foreground = if light { 0 } else { 0xffffff };
        let target = if light { 255 } else { 0 };
        let mix = |to: u32, percent: u32| {
            let channel = |shift: u32| {
                let value = (primary >> shift) & 255;
                (value * (100 - percent) + to * percent + 50) / 100
            };
            let rgb = (channel(16) << 16) | (channel(8) << 8) | channel(0);
            pair(rgb, rgb)
        };
        Self {
            primary: pair(primary, primary),
            primary_foreground: pair(foreground, foreground),
            primary_hover: mix(target, 8),
            primary_active: mix(target, 16),
            brand_subtle: mix(255, 90),
            brand_soft: mix(255, 70),
        }
    }

    pub const fn checked_border(self) -> ColorPair {
        pair(self.primary_foreground.light, self.primary.dark)
    }
}

const fn pair(light: u32, dark: u32) -> ColorPair {
    ColorPair { light, dark }
}

pub const BACKGROUND: ColorPair = pair(0xfafafa, 0x18181b);
pub const FOREGROUND_MUTED: ColorPair = pair(0x71717a, 0xa1a1aa);
pub const BRAND_SUBTLE: ColorPair = pair(0xfdf0f5, 0xfdf0f5);
pub const BRAND_SOFT: ColorPair = pair(0xf6c7d9, 0xf6c7d9);
pub const LINK: ColorPair = ACCENT_FOREGROUND;
pub const PRIMARY: ColorPair = pair(0xf2a7c3, 0xf2a7c3);
pub const PRIMARY_FOREGROUND: ColorPair = pair(0x38232d, 0x38232d);
pub const PRIMARY_HOVER: ColorPair = pair(0xed97b8, 0xed97b8);
pub const PRIMARY_ACTIVE: ColorPair = pair(0xe58aaf, 0xe58aaf);
pub const SURFACE: ColorPair = pair(0xffffff, 0x222225);
pub const SURFACE_RAISED: ColorPair = pair(0xffffff, 0x29292d);
pub const SURFACE_MUTED: ColorPair = pair(0xf4f4f5, 0x27272a);
pub const BORDER: ColorPair = pair(0xe4e4e7, 0x36363b);
pub const OVERLAY: ColorPair = pair(0x18181b, 0x000000);
pub const ACCENT_BACKGROUND: ColorPair = pair(0xfdf0f5, 0x332830);
pub const ACCENT_FOREGROUND: ColorPair = pair(0x98506d, 0xf2a7c3);
pub const INFO_BACKGROUND: ColorPair = pair(0xeef4ff, 0x25334a);
pub const INFO_FOREGROUND: ColorPair = pair(0x295dad, 0xa5c7ff);
pub const SUCCESS_BACKGROUND: ColorPair = pair(0xedf8f1, 0x20352a);
pub const SUCCESS_FOREGROUND: ColorPair = pair(0x23734c, 0x83d8a5);
pub const WARNING_BACKGROUND: ColorPair = pair(0xfff6e5, 0x382f21);
pub const WARNING_FOREGROUND: ColorPair = pair(0x85550d, 0xf5ca79);
pub const SURFACE_HOVER: ColorPair = pair(0xf0f0f2, 0x2d2d31);
pub const SURFACE_ACTIVE: ColorPair = pair(0xe8e8eb, 0x36363b);
pub const BORDER_CONTROL: ColorPair = pair(0x888891, 0x777780);
pub const FOREGROUND: ColorPair = pair(0x242428, 0xf4f4f5);
pub const FOREGROUND_SECONDARY: ColorPair = pair(0x62626c, 0xc4c4cc);
pub const FOCUS: ColorPair = pair(0xa34f72, 0xf2a7c3);
pub const DISABLED_BACKGROUND: ColorPair = pair(0xf0f0f2, 0x2d2d31);
pub const DISABLED_FOREGROUND: ColorPair = pair(0xa1a1aa, 0x71717a);
pub const DANGER_BACKGROUND: ColorPair = pair(0xfff0f1, 0x40282e);
pub const DANGER_FOREGROUND: ColorPair = pair(0xb42338, 0xffa0ad);
pub const CHECKED_BORDER: ColorPair = pair(PRIMARY_FOREGROUND.light, PRIMARY.dark);
pub const OVERLAY_ALPHA_LIGHT: u8 = 0x66;
pub const OVERLAY_ALPHA_DARK: u8 = 0x99;
