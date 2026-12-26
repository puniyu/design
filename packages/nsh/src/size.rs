use nsh_core::prelude::window;
use puniyu_styles::{icon, size};

#[derive(Clone, Copy, PartialEq, Eq, Debug, Default)]
pub enum Size {
    Sm,
    #[default]
    Md,
    Lg,
}

pub(crate) fn narrow() -> bool {
    window().width.0 < size::TABLET
}

pub(crate) fn large_targets() -> bool {
    narrow() || cfg!(any(target_os = "ios", target_os = "android"))
}

impl Size {
    pub(crate) fn height(self) -> f32 {
        if large_targets() {
            return size::TOUCH;
        }
        self.base()
    }

    pub(crate) fn base(self) -> f32 {
        match self {
            Self::Sm => size::SM,
            Self::Md => size::MD,
            Self::Lg => size::LG,
        }
    }

    pub(crate) fn icon(self) -> f32 {
        match self {
            Self::Sm => icon::SM,
            Self::Md => icon::MD,
            Self::Lg => icon::LG,
        }
    }
}
