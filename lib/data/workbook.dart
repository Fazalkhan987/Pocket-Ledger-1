import 'dart:typed_data';
import 'package:excel/excel.dart';
import 'model.dart';

Uint8List buildWorkbook(DateTime month, Iterable<Entry> all) {
  final rows = all.where((e) => monthOf(e.date) == monthOf(month)).toList();
  final totals = Totals(rows);
  final book = Excel.createExcel();
  book.rename('Sheet1', 'Summary');
  final summary = book['Summary'], log = book['Transactions'];
  final header = CellStyle(
    backgroundColorHex: ExcelColor.fromHexString('#184C3B'),
    fontColorHex: ExcelColor.white,
    bold: true,
  );
  final numeric = CellStyle(numberFormat: NumFormat.standard_4);
  Data at(Sheet sheet, int col, int row) =>
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: col, rowIndex: row));
  void headings(Sheet sheet, List<String> fields) {
    sheet.appendRow(fields.map(TextCellValue.new).toList());
    for (var col = 0; col < fields.length; col++) {
      at(sheet, col, 0).cellStyle = header;
    }
    sheet.setRowHeight(0, 24);
  }

  headings(summary, ['Monthly summary', 'Amount (PKR)']);
  summary.appendRow([
    TextCellValue('Period'),
    TextCellValue(dateKey(month).substring(0, 7)),
  ]);
  for (final pair in [
    ('Total income', totals.income),
    ('Total expenses', totals.expense),
    ('Net balance', totals.net),
  ]) {
    summary.appendRow([TextCellValue(pair.$1), DoubleCellValue(pair.$2 / 100)]);
    at(summary, 1, summary.maxRows - 1).cellStyle = numeric;
  }
  summary.setColumnWidth(0, 24);
  summary.setColumnWidth(1, 22);
  headings(log, ['Date', 'Type', 'Category', 'Description', 'Amount (PKR)']);
  for (final e in rows) {
    log.appendRow([
      DateCellValue.fromDateTime(e.date),
      TextCellValue(e.kind == Kind.income ? 'Income' : 'Expense'),
      TextCellValue(e.category),
      TextCellValue(e.note),
      DoubleCellValue(e.cents / 100),
    ]);
    at(log, 4, log.maxRows - 1).cellStyle = numeric;
    at(log, 0, log.maxRows - 1).cellStyle = CellStyle(
      numberFormat: NumFormat.standard_15,
    );
  }
  const widths = [16.0, 14.0, 24.0, 48.0, 22.0];
  for (var i = 0; i < widths.length; i++) {
    log.setColumnWidth(i, widths[i]);
  }
  return Uint8List.fromList(book.encode()!);
}
