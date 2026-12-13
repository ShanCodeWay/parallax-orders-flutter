import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/components/app_card.dart';
import '../../model/export_record.dart';

/// One row of the exported files list.
class ExportCard extends StatelessWidget {
  const ExportCard({super.key, required this.record, required this.onTap});

  final ExportRecord record;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AppCard(
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.surfaceTint,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
                ),
                child: const Icon(Icons.table_chart_outlined, color: AppColors.statGreen),
              ),
              AppSpacing.gapMd,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      record.fileName,
                      style: AppTextStyles.orderId,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    AppSpacing.gapXs,
                    Text(
                      '${record.filter} \u00B7 ${record.rowCount} rows \u00B7 ${record.sizeLabel}',
                      style: AppTextStyles.detail,
                    ),
                    AppSpacing.gapXs,
                    Text(
                      record.createdLabel,
                      style: AppTextStyles.detail.copyWith(color: AppColors.grey),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.grey),
            ],
          ),
        ),
      );
}