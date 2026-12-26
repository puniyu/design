mod number;
use crate::{
    Size,
    button::icon_control,
    i18n::{t, tr},
    paint,
    styles::{color::*, font, radius, spacing},
};
use nsh_core::{AccessibilityState, prelude::*};
pub use number::{InputNumber, input_number};
use std::rc::Rc;

macro_rules! field_options {
    () => {
        pub fn label(mut self, label: impl Into<String>) -> Self {
            self.label = label.into();
            self
        }
        pub fn size(mut self, size: Size) -> Self {
            self.size = size;
            self
        }
        pub fn disabled(mut self, value: impl IntoReactive<bool>) -> Self {
            self.disabled = value.into_reactive();
            self
        }
    };
}
pub(crate) use field_options;

#[derive(Clone, Copy, Default, PartialEq, Eq, Debug)]
pub enum InputType {
    #[default]
    Text,
    Search,
    Password,
    Email,
    Url,
    Tel,
    Decimal,
}
pub struct Input {
    pub(super) value: Signal<String>,
    pub(super) label: String,
    label_key: Option<&'static str>,
    kind: InputType,
    placeholder: String,
    pub(super) size: Size,
    pub(super) disabled: Reactive<bool>,
    readonly: Reactive<bool>,
    pub(super) invalid: Reactive<bool>,
    description: Option<ElementRef>,
    pub(super) rows: Option<u32>,
    limit: Option<u32>,
    pub(super) target: Option<ElementRef>,
    pub(super) submit: Option<Rc<dyn Fn()>>,
    blur: Option<Rc<dyn Fn()>>,
    change: Option<Rc<dyn Fn(String)>>,
}
pub fn input(value: Signal<String>) -> Input {
    Input {
        value,
        label: String::new(),
        label_key: None,
        kind: InputType::Text,
        placeholder: String::new(),
        size: Size::Md,
        disabled: false.into_reactive(),
        readonly: false.into_reactive(),
        invalid: false.into_reactive(),
        description: None,
        rows: None,
        limit: None,
        target: None,
        submit: None,
        blur: None,
        change: None,
    }
}
pub type Textarea = Input;
pub fn textarea(value: Signal<String>) -> Textarea {
    input(value).rows(2)
}
impl Input {
    field_options!();
    pub(crate) fn localized_label(mut self, key: &'static str) -> Self {
        self.label_key = Some(key);
        self
    }
    pub(crate) fn label_text(&self) -> impl Fn() -> String + use<> {
        let label = self.label.clone();
        let key = self.label_key.filter(|_| label.is_empty());
        move || key.map(t).unwrap_or_else(|| label.clone())
    }
    pub fn kind(mut self, kind: InputType) -> Self {
        self.kind = kind;
        self
    }
    pub fn placeholder(mut self, value: impl Into<String>) -> Self {
        self.placeholder = value.into();
        self
    }
    pub fn readonly(mut self, value: impl IntoReactive<bool>) -> Self {
        self.readonly = value.into_reactive();
        self
    }
    pub fn invalid(mut self, value: impl IntoReactive<bool>) -> Self {
        self.invalid = value.into_reactive();
        self
    }
    pub fn described_by(mut self, target: ElementRef) -> Self {
        self.description = Some(target);
        self
    }
    pub fn rows(mut self, rows: u32) -> Self {
        self.rows = Some(rows.max(1));
        self
    }
    pub fn max_length(mut self, value: u32) -> Self {
        self.limit = Some(value);
        self
    }
    pub fn element_ref(mut self, target: ElementRef) -> Self {
        self.target = Some(target);
        self
    }
    pub fn on_submit(mut self, f: impl Fn() + 'static) -> Self {
        self.submit = Some(Rc::new(f));
        self
    }
    pub fn on_blur(mut self, f: impl Fn() + 'static) -> Self {
        self.blur = Some(Rc::new(f));
        self
    }
    /// Receives proposed edits. When set, the caller must update the value signal to accept an edit.
    pub fn on_change(mut self, f: impl Fn(String) + 'static) -> Self {
        self.change = Some(Rc::new(f));
        self
    }
}
impl IntoElement for Input {
    fn into_element(self) -> AnyElement {
        self.render(false)
    }
}
impl Input {
    pub(crate) fn render(self, trailing_button: bool) -> AnyElement {
        let label = self.label_text();
        let disabled = computed(move || self.disabled.get());
        let invalid = computed(move || self.invalid.get());
        let readonly = computed(move || self.readonly.get());
        let keyboard = match self.kind {
            InputType::Email => KeyboardType::Email,
            InputType::Tel => KeyboardType::Phone,
            InputType::Url => KeyboardType::Url,
            InputType::Decimal => KeyboardType::Decimal,
            _ => KeyboardType::Default,
        };
        let mut node = nsh_core::element::input()
            .value(self.value)
            .label(label)
            .placeholder(self.placeholder)
            .keyboard_type(keyboard)
            .masked(self.kind == InputType::Password)
            .multiline(self.rows.is_some())
            .readonly(readonly)
            .disabled(disabled)
            .focusable(move || !disabled.get())
            .accessibility_state(move || AccessibilityState {
                disabled: disabled.get(),
                invalid: invalid.get(),
                ..Default::default()
            })
            .accessibility_described_by(self.description)
            .w_full()
            .h(move || px(self.size.height() + self.rows.map_or(0., |n| (n - 1) as f32 * 20.)))
            .px(px(spacing::MD))
            .rounded(px(radius::MD))
            .text_size(px(font::LABEL_SIZE))
            .text_color(move || {
                paint(if disabled.get() {
                    DISABLED_FOREGROUND
                } else {
                    FOREGROUND
                })
            })
            .bg(move || {
                paint(if disabled.get() {
                    DISABLED_BACKGROUND
                } else {
                    SURFACE
                })
            })
            .ring_inset()
            .ring(px(1.))
            .ring_color(move || {
                paint(if invalid.get() && !disabled.get() {
                    DANGER_FOREGROUND
                } else {
                    BORDER_CONTROL
                })
            })
            .active(move |s| {
                s.ring(move || {
                    px(if disabled.get() || readonly.get() {
                        1.
                    } else {
                        2.
                    })
                })
            })
            .focus_visible(|s| {
                s.outline(px(2.))
                    .outline_offset(px(2.))
                    .outline_color(paint(FOCUS))
            })
            .on_change(move |s: &str| {
                if !disabled.get() && !readonly.get() {
                    if let Some(f) = &self.change {
                        f(s.to_owned())
                    } else {
                        self.value.set(s.to_owned())
                    }
                }
            });
        let hover = move |s: nsh_core::element::StyleRefinement| {
            s.ring_color(move || {
                paint(if disabled.get() {
                    BORDER_CONTROL
                } else if invalid.get() {
                    DANGER_FOREGROUND
                } else {
                    FOREGROUND_SECONDARY
                })
            })
        };
        node = if trailing_button {
            node.pr(move || px(self.size.height() + spacing::XS))
                .group_hover(hover)
        } else {
            node.hover(hover)
        };
        if let Some(target) = self.target {
            node = node.element_ref(&target)
        }
        if let Some(limit) = self.limit {
            node = node.max_length(limit)
        }
        if let Some(f) = self.submit {
            node = node.on_submit(move |_: &str| f())
        }
        if let Some(f) = self.blur {
            node = node.on_blur(move || f())
        }
        node.into_element()
    }
}

pub(crate) fn stepper(
    field: Input,
    blocked: impl Fn() -> bool + Copy + 'static,
    step: impl Fn(i32) + Copy + 'static,
) -> AnyElement {
    let control = |label: &'static str, action: &'static str, delta| {
        let name = field.label_text();
        icon_control(
            field.size,
            move || tr(action, &[("label", &name())]),
            blocked,
            text(label)
                .text_size(px(field.size.icon()))
                .font_weight(FontWeight::MEDIUM)
                .line_height(nsh_core::LineHeight::Multiple(1.))
                .text_center()
                .text_color(move || {
                    paint(if blocked() {
                        DISABLED_FOREGROUND
                    } else {
                        FOREGROUND
                    })
                }),
        )
        .on_press(move || {
            if !blocked() {
                step(delta)
            }
        })
    };
    let minus = control("−", "input.decrease", -1);
    let plus = control("+", "input.increase", 1);
    view()
        .flex_row()
        .items_center()
        .gap(px(6.))
        .child(minus)
        .child(
            view()
                .flex_1()
                .min_w(px(0.))
                .on_key_down(move |e: &KeyEvent| match e.key.as_ref() {
                    "ArrowUp" if !blocked() => step(1),
                    "ArrowDown" if !blocked() => step(-1),
                    _ => {}
                })
                .child(field),
        )
        .child(plus)
        .into_element()
}
