pub use super::ColorPair;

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
