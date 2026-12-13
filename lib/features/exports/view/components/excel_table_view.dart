import 'package:flutter/material.dart';
import '../../../../core/services/excel_reader.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/components/status_chip.dart';

/// Shows one sheet as a table: sticky header, striped rows, and horizontal
/// scrolling when the columns are wider than the screen.
class ExcelTableView extends StatelessWidget {
  const ExcelTableView({super.key, required this.sheet});

  final ExcelSheetData sheet;

  static const double _rowHeight = 44;

  /// Column width from the longest text in the column.
  double _width(int column) {
    var longest = sheet.headers[column].length;
    for (final row in sheet.rows) {
      if (row[column].length > longest) longest = row[column].length;
    }
    return (longest * 8.5 + 32).clamp(72.0, 260.0).toDouble();
  }

  @override
  Widget build(BuildContext context) {
    if (sheet.columnCount == 0) {
      return Center(child: Text('This sheet is empty', style: AppTextStyles.subtitle));
    }

    final base = [for (var c = 0; c < sheet.columnCount; c++) _width(c)];
    final total = base.fold<double>(0, (sum, w) => sum + w);

    return LayoutBuilder(
      builder: (context, constraints) {
        // Stretch the columns to fill the screen when the table is narrower.
        final scale = total < constraints.maxWidth ? constraints.maxWidth / total : 1.0;
        final widths = [for (final w in base) w * scale];

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: total * scale,
            child: Column(
              children: [
                _TableRow(
                  cells: sheet.headers,
                  widths: widths,
                  headers: sheet.headers,
                  isHeader: true,
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: sheet.rows.length,
                    itemBuilder: (context, i) => _TableRow(
                      cells: sheet.rows[i],
                      widths: widths,
                      headers: sheet.headers,
                      shaded: i.isOdd,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TableRow extends StatelessWidget {
  const _TableRow({
    required this.cells,
    required this.widths,
    required this.headers,
    this.isHeader = false,
    this.shaded = false,
  });

  final List<String> cells;
  final List<double> widths;
  final List<String> headers;
  final bool isHeader;
  final bool shaded;

  Widget _cell(int column) {
    final text = cells[column];

    if (isHeader) {
      return Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextStyles.label.copyWith(fontSize: 14, fontWeight: FontWeight.w700),
      );
    }
    // Reuse the status chip so statuses look the same as in the orders list.
    if (headers[column] == 'Status' && text.isNotEmpty) {
      return StatusChip(status: text);
    }
    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppTextStyles.detail,
    );
  }

  @override
  Widget build(BuildContext context) => Container(
        height: ExcelTableView._rowHeight,
        decoration: BoxDecoration(
          color: isHeader
              ? AppColors.surfaceTint
              : (shaded ? AppColors.background : AppColors.white),
          border: const Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
        ),
        child: Row(
          children: [
            for (var c = 0; c < cells.length; c++)
              SizedBox(
                width: widths[c],
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Align(alignment: Alignment.centerLeft, child: _cell(c)),
                ),
              ),
          ],
        ),
      );
}