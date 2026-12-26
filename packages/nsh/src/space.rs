use nsh_core::prelude::*;
use puniyu_styles::spacing;

#[derive(Clone, Copy, Default)]
pub enum SpaceAlign {
    Start,
    #[default]
    Center,
    End,
}

pub struct Space {
    children: Vec<AnyElement>,
    vertical: bool,
    wrap: bool,
    gap: f32,
    align: SpaceAlign,
}

pub fn space(children: impl IntoIterator<Item = impl IntoElement>) -> Space {
    Space {
        children: children
            .into_iter()
            .map(IntoElement::into_element)
            .collect(),
        vertical: false,
        wrap: false,
        gap: spacing::SM,
        align: SpaceAlign::Center,
    }
}

impl Space {
    pub fn vertical(mut self, vertical: bool) -> Self {
        self.vertical = vertical;
        self
    }
    pub fn wrap(mut self, wrap: bool) -> Self {
        self.wrap = wrap;
        self
    }
    pub fn gap(mut self, gap: f32) -> Self {
        self.gap = gap.max(0.);
        self
    }
    pub fn align(mut self, align: SpaceAlign) -> Self {
        self.align = align;
        self
    }
}

impl IntoElement for Space {
    fn into_element(self) -> AnyElement {
        let node = view().max_w_full().gap(px(self.gap));
        let mut node = if self.vertical {
            node.flex_col()
        } else {
            node.flex_row()
        };
        if self.wrap {
            node = node.flex_wrap();
        }
        match self.align {
            SpaceAlign::Start => node.items_start(),
            SpaceAlign::Center => node.items_center(),
            SpaceAlign::End => node.items_end(),
        }
        .children(self.children)
        .into_element()
    }
}
