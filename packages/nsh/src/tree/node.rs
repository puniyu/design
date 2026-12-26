use crate::NavigationItem;

pub struct TreeNode<T> {
    pub(super) item: NavigationItem<T>,
    pub(super) children: Vec<Self>,
    pub(super) href: Option<String>,
}
impl<T> TreeNode<T> {
    pub fn new(value: T, label: impl Into<String>) -> Self {
        Self {
            item: NavigationItem::new(value, label),
            children: vec![],
            href: None,
        }
    }
    pub fn disabled(mut self, disabled: bool) -> Self {
        self.item.disabled = disabled;
        self
    }
    pub fn children(mut self, items: impl IntoIterator<Item = Self>) -> Self {
        self.children = items.into_iter().collect();
        self
    }
    pub fn href(mut self, url: impl Into<String>) -> Self {
        self.href = Some(url.into());
        self
    }
}
