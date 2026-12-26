use super::Variant;
use crate::paint;
use nsh_core::prelude::AdaptiveColor;
use puniyu_styles::{ColorPair, color::*};

#[derive(Clone, Copy)]
pub(super) enum Interaction {
    Idle,
    Hovered,
    Pressed,
}

#[derive(Clone, Copy)]
pub(super) struct Colors {
    base: AdaptiveColor,
    hover: ColorPair,
    active: ColorPair,
    text: ColorPair,
}

impl Variant {
    pub(super) fn colors(self, brand: Brand) -> Colors {
        let (base, hover, active, text) = match self {
            Self::Primary => (
                paint(brand.primary),
                brand.primary_hover,
                brand.primary_active,
                brand.primary_foreground,
            ),
            Self::Secondary => (paint(SURFACE), SURFACE_HOVER, SURFACE_ACTIVE, FOREGROUND),
            Self::Ghost => (
                AdaptiveColor::TRANSPARENT,
                SURFACE_HOVER,
                SURFACE_ACTIVE,
                FOREGROUND,
            ),
            Self::Danger => (
                paint(DANGER_BACKGROUND),
                DANGER_BACKGROUND,
                DANGER_BACKGROUND,
                DANGER_FOREGROUND,
            ),
        };
        Colors {
            base,
            hover,
            active,
            text,
        }
    }
}

impl Colors {
    pub(super) fn foreground(self, disabled: bool) -> AdaptiveColor {
        paint(if disabled {
            DISABLED_FOREGROUND
        } else {
            self.text
        })
    }

    pub(super) fn background(
        self,
        disabled: bool,
        busy: bool,
        interaction: Interaction,
    ) -> AdaptiveColor {
        if disabled {
            return paint(DISABLED_BACKGROUND);
        }
        if busy {
            return self.base;
        }
        match interaction {
            Interaction::Idle => self.base,
            Interaction::Hovered => paint(self.hover),
            Interaction::Pressed => paint(self.active),
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn disabled_and_busy_override_pointer_feedback() {
        let colors = Variant::Primary.colors(Brand::default());
        for interaction in [
            Interaction::Idle,
            Interaction::Hovered,
            Interaction::Pressed,
        ] {
            assert_eq!(
                colors.background(true, true, interaction),
                paint(DISABLED_BACKGROUND)
            );
            assert_eq!(colors.background(false, true, interaction), paint(PRIMARY));
        }
        assert_eq!(
            colors.background(false, false, Interaction::Pressed),
            paint(PRIMARY_ACTIVE)
        );
        assert_eq!(
            colors.background(false, false, Interaction::Hovered),
            paint(PRIMARY_HOVER)
        );
    }
}
