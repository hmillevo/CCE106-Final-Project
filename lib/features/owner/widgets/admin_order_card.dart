import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/order_model.dart';

/// Expandable order card shown on the owner's Manage Orders screen.
/// Displays customer info, items, and action buttons based on current status.
class AdminOrderCard extends StatefulWidget {
  final OrderModel order;
  final void Function(OrderStatus) onStatusChange;
  final VoidCallback? onVerifyPickup;
  final VoidCallback? onReject;
  final bool showDate;

  const AdminOrderCard({
    super.key,
    required this.order,
    required this.onStatusChange,
    this.onVerifyPickup,
    this.onReject,
    this.showDate = false,
  });

  @override
  State<AdminOrderCard> createState() => _AdminOrderCardState();
}

class _AdminOrderCardState extends State<AdminOrderCard> {
  bool _expanded = false;

  Color get _statusColor {
    switch (widget.order.orderStatus) {
      case OrderStatus.pending:
        return AppColors.statusPending;
      case OrderStatus.accepted:
        return AppColors.statusAccepted;
      case OrderStatus.preparing:
        return AppColors.statusPreparing;
      case OrderStatus.ready:
        return AppColors.statusReady;
      case OrderStatus.completed:
        return AppColors.success;
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: _statusColor.withAlpha(80), width: 1.5),
      ),
      child: Column(
        children: [
          // ── Header row ───────────────────────────────────────────────
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  // Status indicator dot
                  Container(
                    width: 12,
                    height: 12,
                    margin: const EdgeInsets.only(right: 10),
                    decoration: BoxDecoration(
                      color: _statusColor,
                      shape: BoxShape.circle,
                    ),
                  ),

                  // Order info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              order.customerName,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: _statusColor.withAlpha(20),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                order.pickupCode,
                                style: TextStyle(
                                  color: _statusColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${order.itemCount} item${order.itemCount == 1 ? '' : 's'}  •  ${Formatters.peso(order.totalAmount)}  •  ${widget.showDate ? Formatters.dateTime(order.createdAt) : Formatters.timeOnly(order.createdAt)}',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Status badge
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _statusColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          order.orderStatus.label,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Icon(
                        _expanded
                            ? Icons.keyboard_arrow_up
                            : Icons.keyboard_arrow_down,
                        size: 18,
                        color: AppColors.textHint,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // ── Expanded detail ──────────────────────────────────────────
          if (_expanded) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Items
                  ...order.items.map(
                    (item) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${item.productName}  ×${item.quantity}',
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                          Text(
                            Formatters.peso(item.subtotal),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Divider(height: 16),

                  // Customer phone + payment
                  Row(
                    children: [
                      const Icon(Icons.phone_outlined,
                          size: 14, color: AppColors.textSecondary),
                      const SizedBox(width: 6),
                      Text(
                        Formatters.phone(order.customerPhone),
                        style: const TextStyle(fontSize: 13),
                      ),
                      const SizedBox(width: 16),
                      const Icon(Icons.payments_outlined,
                          size: 14, color: AppColors.textSecondary),
                      const SizedBox(width: 6),
                      Text(
                        order.paymentMethod.label,
                        style: const TextStyle(fontSize: 13),
                      ),
                    ],
                  ),
                  if (order.paymentReference.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.confirmation_number_outlined,
                            size: 14, color: AppColors.textSecondary),
                        const SizedBox(width: 6),
                        Text(
                          'Ref: ${order.paymentReference}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 14),

                  // ── Action buttons ───────────────────────────────────
                  _ActionButtons(
                    order: order,
                    onStatusChange: widget.onStatusChange,
                    onVerifyPickup: widget.onVerifyPickup,
                    onReject: widget.onReject,
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ─── Status-aware action buttons ─────────────────────────────────────────────

class _ActionButtons extends StatelessWidget {
  final OrderModel order;
  final void Function(OrderStatus) onStatusChange;
  final VoidCallback? onVerifyPickup;
  final VoidCallback? onReject;

  const _ActionButtons({
    required this.order,
    required this.onStatusChange,
    this.onVerifyPickup,
    this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    switch (order.orderStatus) {
      case OrderStatus.pending:
        return Row(
          children: [
            Expanded(
              child: _btn(
                label: AppStrings.accept,
                color: AppColors.statusAccepted,
                icon: Icons.thumb_up_alt_outlined,
                onTap: () => onStatusChange(OrderStatus.accepted),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _btn(
                label: AppStrings.reject,
                color: AppColors.error,
                icon: Icons.close_rounded,
                onTap: () => _confirmReject(context),
              ),
            ),
          ],
        );

      case OrderStatus.accepted:
        return _btn(
          label: AppStrings.markPreparing,
          color: AppColors.statusPreparing,
          icon: Icons.restaurant_rounded,
          onTap: () => onStatusChange(OrderStatus.preparing),
        );

      case OrderStatus.preparing:
        return _btn(
          label: AppStrings.markReady,
          color: AppColors.statusReady,
          icon: Icons.notifications_active_rounded,
          onTap: () => onStatusChange(OrderStatus.ready),
        );

      case OrderStatus.ready:
        return _btn(
          label: AppStrings.verifyPickup,
          color: AppColors.primary,
          icon: Icons.qr_code_scanner_rounded,
          onTap: onVerifyPickup,
        );

      case OrderStatus.completed:
        final isRefunded = order.paymentStatus == 'refunded';
        return Row(
          children: [
            Icon(
              isRefunded ? Icons.cancel_outlined : Icons.check_circle,
              color: isRefunded ? AppColors.error : AppColors.success,
              size: 18,
            ),
            const SizedBox(width: 6),
            Text(
              isRefunded ? 'Declined / Refunded' : 'Paid',
              style: TextStyle(
                color: isRefunded ? AppColors.error : AppColors.success,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        );
    }
  }

  Future<void> _confirmReject(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reject Order?'),
        content: Text(
            'Reject order from ${order.customerName}? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(AppStrings.reject,
                style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      if (onReject != null) {
        onReject!();
      } else {
        onStatusChange(OrderStatus.completed);
      }
    }
  }

  Widget _btn({
    required String label,
    required Color color,
    required IconData icon,
    required VoidCallback? onTap,
  }) {
    return SizedBox(
      height: 42,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 18),
        label: Text(label, style: const TextStyle(fontSize: 13)),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          padding: const EdgeInsets.symmetric(horizontal: 12),
        ),
      ),
    );
  }
}

// Keep AppStrings accessible inside this file — using the imported app_strings.dart
