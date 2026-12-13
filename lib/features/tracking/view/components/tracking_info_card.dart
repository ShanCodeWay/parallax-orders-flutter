import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/components/label_value_row.dart';
import '../../../../shared/components/status_chip.dart';
import '../../model/tracking_model.dart';

/// Bottom card: order number, status, progress, route and times.
class TrackingInfoCard extends StatelessWidget {
  const TrackingInfoCard({super.key, required this.tracking});

  final TrackingModel tracking;

  static final _format = DateFormat('dd/MM/yyyy HH:mm');

  @override
  Widget build(BuildContext context) {
    final t = tracking;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppSpacing.md),
        ),
      boxShadow: [
  BoxShadow(
    color: Colors.black.withOpacity(0.08),
    blurRadius: 12,
    offset: const Offset(0, 4),
  ),
],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(t.orderNumber, style: AppTextStyles.title)),
                StatusChip(status: t.status),
              ],
            ),
            AppSpacing.gapMd,
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: t.progress,
                minHeight: 6,
                color: AppColors.primary,
                backgroundColor: AppColors.surfaceTint,
              ),
            ),
            AppSpacing.gapMd,
            Row(
              children: [
                Expanded(
                  child: _Place(icon: Icons.store, color: AppColors.statGreen, name: t.origin.name),
                ),
                const Icon(Icons.arrow_forward, color: AppColors.grey, size: 18),
                Expanded(
                  child: _Place(
                    icon: Icons.location_on,
                    color: AppColors.statRed,
                    name: t.destination.name,
                    alignEnd: true,
                  ),
                ),
              ],
            ),
            AppSpacing.gapMd,
            if (t.estimatedDelivery != null)
              LabelValueRow(label: 'ETA', text: _format.format(t.estimatedDelivery!)),
            if (t.updatedAt != null)
              LabelValueRow(label: 'Updated', text: _format.format(t.updatedAt!)),
          ],
        ),
      ),
    );
  }
}

class _Place extends StatelessWidget {
  const _Place({
    required this.icon,
    required this.color,
    required this.name,
    this.alignEnd = false,
  });

  final IconData icon;
  final Color color;
  final String name;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: alignEnd ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 6),
          Flexible(
            child: Text(name, style: AppTextStyles.detail, overflow: TextOverflow.ellipsis),
          ),
        ],
      );
}