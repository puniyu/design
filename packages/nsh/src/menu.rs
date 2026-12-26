use crate::{Tree, TreeNode};
use nsh_core::prelude::Signal;

pub fn menu<T>(value: Signal<T>, nodes: impl IntoIterator<Item = TreeNode<T>>) -> Tree<T> {
    crate::tree::new(value, nodes, true, "导航".into())
}
