import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../features/orders/model/order_model.dart';
import 'app_card.dart';
import 'status_chip.dart';

enum OrderAction { viewDetails, addRemark, track }

/// One row in the orders list: order number, status chip, 3-dot menu.
class OrderCard extends StatelessWidget {
  const OrderCard({super.key, required this.order, this.onTap, this.onAction});

  final OrderModel order;
  final VoidCallback? onTap;
  final ValueChanged<OrderAction>? onAction;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AppCard(
          padding: const EdgeInsets.only(left: AppSpacing.md, right: AppSpacing.xs),
          child: Row(
            children: [
              Expanded(child: Text(order.orderNumber, style: AppTextStyles.orderId)),
              StatusChip(status: order.status),
              PopupMenuButton<OrderAction>(
                icon: const Icon(Icons.more_vert, color: AppColors.grey),
                onSelected: onAction,
                itemBuilder: (_) => const [
                  PopupMenuItem(value: OrderAction.viewDetails, child: Text('View details')),
                  PopupMenuItem(value: OrderAction.addRemark, child: Text('Add remark')),
                  PopupMenuItem(value: OrderAction.track, child: Text('Track order')),
                ],
              ),
            ],
          ),
        ),
      );
}