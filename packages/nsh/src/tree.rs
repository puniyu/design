use crate::NavigationItem;
use crate::i18n::{t, tr};
use crate::navigation::{caption, control, key, toggle};
use crate::styles::spacing;
use nsh_core::AccessibilityCurrent as Current;
use nsh_core::prelude::*;
use std::rc::Rc;

mod node;
pub use node::TreeNode;
pub struct Tree<T> {
    nodes: Vec<TreeNode<T>>,
    value: Signal<T>,
    expanded: Option<Signal<Vec<T>>>,
    menu: bool,
    label: Reactive<SharedString>,
}
pub fn tree<T>(value: Signal<T>, nodes: impl IntoIterator<Item = TreeNode<T>>) -> Tree<T> {
    new(value, nodes, false)
}

pub(crate) fn new<T>(
    value: Signal<T>,
    nodes: impl IntoIterator<Item = TreeNode<T>>,
    menu: bool,
) -> Tree<T> {
    Tree {
        value,
        nodes: nodes.into_iter().collect(),
        expanded: None,
        menu,
        label: (move || {
            t(if menu {
                "navigation.menu"
            } else {
                "tree.label"
            })
        })
        .into_reactive(),
    }
}
impl<T> Tree<T> {
    pub fn expanded(mut self, expanded: Signal<Vec<T>>) -> Self {
        self.expanded = Some(expanded);
        self
    }
    pub fn label(mut self, label: impl Into<String>) -> Self {
        self.label = label.into().into_reactive();
        self
    }
}
struct Row<T> {
    item: NavigationItem<T>,
    parent: Option<usize>,
    depth: usize,
    branch: bool,
    handle: ElementRef,
    href: Option<String>,
}
fn flatten<T>(
    rows: &mut Vec<Row<T>>,
    nodes: Vec<TreeNode<T>>,
    parent: Option<usize>,
    depth: usize,
) {
    for node in nodes {
        let index = rows.len();
        rows.push(Row {
            item: node.item,
            parent,
            depth,
            branch: !node.children.is_empty(),
            handle: element_ref(),
            href: node.href,
        });
        flatten(rows, node.children, Some(index), depth + 1);
    }
}
impl<T: Clone + PartialEq + 'static> IntoElement for Tree<T> {
    fn into_element(self) -> AnyElement {
        let Self {
            nodes,
            value,
            expanded,
            menu,
            label,
        } = self;
        let expanded = expanded.unwrap_or_else(|| signal(vec![]));
        let mut rows = vec![];
        flatten(&mut rows, nodes, None, 0);
        let rows = Rc::new(rows);
        if menu {
            let data = rows.clone();
            effect(move || {
                let v = value.get();
                let mut parent = data
                    .iter()
                    .find(|r| !r.branch && r.item.value == v)
                    .and_then(|r| r.parent);
                let mut list = untracked(move || expanded.get());
                let len = list.len();
                while let Some(p) = parent {
                    let r = &data[p];
                    if !list.contains(&r.item.value) {
                        list.push(r.item.value.clone())
                    }
                    parent = r.parent;
                }
                if len != list.len() {
                    expanded.set(list)
                }
            });
        }
        let data = rows.clone();
        #[derive(PartialEq)]
        struct Visibility {
            visible: bool,
            open: bool,
        }
        let visible = computed(move || {
            expanded.with(|list| {
                let mut shown = Vec::<Visibility>::with_capacity(data.len());
                for row in data.iter() {
                    let visible = row.parent.is_none_or(|p| shown[p].open);
                    let open = visible
                        && row.branch
                        && (!menu || !row.item.disabled)
                        && list.contains(&row.item.value);
                    shown.push(Visibility { visible, open });
                }
                Rc::new(shown)
            })
        });
        let mut root = view()
            .p(px(spacing::XS))
            .role(if menu {
                AccessibilityRole::Navigation
            } else {
                AccessibilityRole::Tree
            })
            .label(label);
        for i in 0..rows.len() {
            let rows = rows.clone();
            root = root.child(when(
                move || visible.get()[i].visible,
                move || {
                    let row = &rows[i];
                    let disabled = row.item.disabled;
                    let branch = row.branch;
                    let handle = row.handle;
                    let v = row.item.value.clone();
                    let selected = computed(move || (!menu || !branch) && value.get() == v);
                    let open = computed(move || visible.get()[i].open);
                    let v = row.item.value.clone();
                    let href = row.href.clone();
                    let data = rows.clone();
                    let mut node = control(row.item.label.clone(), disabled, selected)
                        .element_ref(&handle)
                        .justify_start()
                        .pl(px(spacing::SM + row.depth as f32 * 20.))
                        .role(if !menu {
                            AccessibilityRole::TreeItem
                        } else if href.is_some() && !branch {
                            AccessibilityRole::Link
                        } else {
                            AccessibilityRole::Button
                        })
                        .accessibility_state(move || AccessibilityState {
                            disabled,
                            selected: !menu && selected.get(),
                            expanded: branch.then(|| open.get()),
                            current: (menu && selected.get()).then_some(Current::Page),
                            ..Default::default()
                        })
                        .on_press(move || {
                            if disabled {
                                return;
                            }
                            if menu && branch {
                                toggle(expanded, &v, true)
                            } else {
                                value.set(v.clone());
                                if menu && let Some(url) = &href {
                                    drop(open_url(url.clone()));
                                }
                            }
                        })
                        .on_key_down(move |e: &KeyEvent| {
                            if disabled {
                                return;
                            }
                            let shown = visible.get();
                            let enabled: Vec<_> = data
                                .iter()
                                .enumerate()
                                .filter(|(n, r)| shown[*n].visible && !r.item.disabled)
                                .map(|(n, _)| n)
                                .collect();
                            let Some(pos) = enabled.iter().position(|n| *n == i) else {
                                return;
                            };
                            let row = &data[i];
                            let target = match key(e) {
                                "Home" => enabled.first().copied(),
                                "End" => enabled.last().copied(),
                                "ArrowDown" => enabled
                                    .get(pos + 1)
                                    .copied()
                                    .or_else(|| menu.then(|| enabled[0])),
                                "ArrowUp" => pos
                                    .checked_sub(1)
                                    .map(|n| enabled[n])
                                    .or_else(|| menu.then(|| enabled[enabled.len() - 1])),
                                "ArrowRight" if branch && !open.get() => {
                                    toggle(expanded, &row.item.value, true);
                                    None
                                }
                                "ArrowRight" => {
                                    enabled.iter().copied().find(|n| data[*n].parent == Some(i))
                                }
                                "ArrowLeft" if open.get() => {
                                    toggle(expanded, &row.item.value, true);
                                    None
                                }
                                "ArrowLeft" => row.parent.filter(|p| !data[*p].item.disabled),
                                _ => None,
                            };
                            if let Some(n) = target {
                                data[n].handle.focus()
                            }
                        });
                    if branch {
                        let v = row.item.value.clone();
                        let arrow = if menu {
                            view()
                                .w(move || px(crate::Size::Md.height()))
                                .min_h(move || px(crate::Size::Md.height()))
                                .items_center()
                                .justify_center()
                                .child(caption(
                                    move || if open.get() { "▾" } else { "▸" },
                                    disabled,
                                    move || selected.get(),
                                ))
                        } else {
                            crate::button::icon_control(
                                crate::Size::Md,
                                {
                                    let label = row.item.label.clone();
                                    move || tr("tree.toggle", &[("label", &label)])
                                },
                                move || disabled,
                                text(move || if open.get() { "▾" } else { "▸" })
                                    .text_size(px(crate::Size::Md.icon()))
                                    .text_color(move || {
                                        use crate::styles::color::*;
                                        crate::paint(if disabled {
                                            DISABLED_FOREGROUND
                                        } else if selected.get() {
                                            ACCENT_FOREGROUND
                                        } else {
                                            FOREGROUND
                                        })
                                    }),
                            )
                            .focusable(false)
                            .on_press(move || {
                                if !disabled {
                                    toggle(expanded, &v, true)
                                }
                            })
                        };
                        node = node.child(arrow);
                    } else if !menu {
                        node = node.child(view().w(move || px(crate::Size::Md.height())));
                    }
                    node.child(caption(row.item.label.clone(), disabled, move || {
                        selected.get()
                    }))
                },
            ));
        }
        root.into_element()
    }
}
