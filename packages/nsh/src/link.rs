use crate::{navigation::control, paint, styles::color::*};
use nsh_core::prelude::*;

type Navigate = Box<dyn Fn(&str, bool)>;

pub struct Link {
    label: String,
    href: String,
    external: bool,
    disabled: bool,
    navigate: Option<Navigate>,
}

pub fn link(label: impl Into<String>, href: impl Into<String>) -> Link {
    Link {
        label: label.into(),
        href: href.into(),
        external: false,
        disabled: false,
        navigate: None,
    }
}

impl Link {
    pub fn disabled(mut self, disabled: bool) -> Self {
        self.disabled = disabled;
        self
    }
    pub fn external(mut self, external: bool) -> Self {
        self.external = external;
        self
    }
    pub fn on_navigate(mut self, navigate: impl Fn(&str, bool) + 'static) -> Self {
        self.navigate = Some(Box::new(navigate));
        self
    }
}

impl IntoElement for Link {
    fn into_element(self) -> AnyElement {
        let disabled = self.disabled || self.navigate.is_none();
        let mut root = control(self.label.clone(), disabled, false)
            .role(AccessibilityRole::Link)
            .child(
                text(self.label)
                    .underline()
                    .underline_offset(px(2.))
                    .text_color(paint(if disabled { DISABLED_FOREGROUND } else { LINK })),
            );
        if !disabled && let Some(navigate) = self.navigate {
            root = root.on_press(move || navigate(&self.href, self.external));
        }
        root.into_element()
    }
}
