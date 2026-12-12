import 'package:flutter/material.dart';
import '../../core/theme/app_spacing.dart';
import 'stat_item.dart';

/// Lays out StatItems in rows of [columns] with equal widths.
class StatGrid extends StatelessWidget {
  const StatGrid({super.key, required this.items, this.columns = 2});

  final List<StatItem> items;
  final int columns;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < items.length; i += columns) {
      final slice = items.skip(i).take(columns).toList();
      rows.add(Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var j = 0; j < columns; j++)
            Expanded(child: j < slice.length ? slice[j] : const SizedBox()),
        ],
      ));
      if (i + columns < items.length) rows.add(AppSpacing.gapLg);
    }
    return Column(children: rows);
  }
}