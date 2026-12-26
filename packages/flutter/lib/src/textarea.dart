import 'input.dart';

class PTextarea extends PInput {
  const PTextarea({
    super.key,
    super.value,
    super.initialValue,
    super.onChanged,
    super.size,
    super.disabled,
    super.readOnly,
    super.invalid,
    super.placeholder,
    super.label,
    super.focusNode,
    super.maxLength,
    int rows = 2,
    bool autosize = false,
    int? minRows,
    int? maxRows,
  }) : assert(rows > 0),
       assert(minRows == null || minRows > 0),
       super(
         rows: autosize ? minRows ?? rows : rows,
         maxRows: !autosize
             ? rows
             : maxRows != null && maxRows < (minRows ?? rows)
             ? minRows ?? rows
             : maxRows,
       );
}
