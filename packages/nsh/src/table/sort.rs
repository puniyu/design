use super::TableColumn;

pub(super) fn sorted_rows<'a, T>(
    rows: &'a [T],
    columns: &[TableColumn<T>],
    sort: Option<(usize, bool)>,
) -> Vec<&'a T> {
    let mut order: Vec<_> = rows.iter().collect();
    if let Some((i, ascending)) = sort
        && let Some(compare) = &columns[i].compare
    {
        order.sort_by(|a, b| {
            if ascending {
                compare(a, b)
            } else {
                compare(b, a)
            }
        })
    }
    order
}
