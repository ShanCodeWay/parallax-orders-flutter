import 'package:flutter/material.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/components/label_value_row.dart';
import '../../../../shared/components/tag_chip.dart';
import '../../../../shared/components/timeline_tile.dart';
import '../../model/remark_model.dart';

class RemarksList extends StatelessWidget {
  const RemarksList({super.key, required this.remarks});

  final List<RemarkModel> remarks;

  @override
  Widget build(BuildContext context) {
    if (remarks.isEmpty) {
      return Center(child: Text('No remarks yet', style: AppTextStyles.subtitle));
    }
    return ListView.builder(
      itemCount: remarks.length,
      itemBuilder: (_, i) {
        final r = remarks[i];
        return TimelineTile(
          isLast: i == remarks.length - 1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LabelValueRow(label: 'Remarked By', text: r.remarkedBy),
              LabelValueRow(label: 'Remark', text: r.remark),
              LabelValueRow(
                label: 'Tags',
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: r.tags.isEmpty
                      ? const [TagChip(label: 'No Specified Tags')]
                      : [for (final t in r.tags) TagChip(label: t)],
                ),
              ),
              LabelValueRow(label: 'Remark Date', text: r.formattedDate),
              LabelValueRow(label: 'Read By', text: '${r.readBy}'),
            ],
          ),
        );
      },
    );
  }
}