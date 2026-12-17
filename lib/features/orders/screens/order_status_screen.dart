import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/order_model.dart';
import '../../../providers/order_provider.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../checkout/widgets/ewallet_payment_dialogs.dart';

class OrderStatusScreen extends StatelessWidget {
  const OrderStatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Accept order passed as argument (from confirmation screen)
    // or find it live from provider if navigated from elsewhere.
    final arg = ModalRoute.of(context)!.settings.arguments;
    final passedOrder = arg as OrderModel?;

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.orderStatusTitle)),
      body: passedOrder == null
          ? const Center(child: Text('Order not found.'))
          : _OrderStatusBody(initialOrder: passedOrder),
    );
  }
}

class _OrderStatusBody extends StatelessWidget {
  final OrderModel initialOrder;

  const _OrderStatusBody({required this.initialOrder});

  @override
  Widget build(BuildContext context) {
    // Keep reading from provider so status updates (e.g. by owner) are live.
    final orderProvider = context.watch<OrderProvider>();
    final order =
        orderProvider.findById(initialOrder.id) ?? initialOrder;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Pickup code banner ─────────────────────────────────────────
          _PickupBanner(order: order),
          const SizedBox(height: 28),

          // ── Status stepper ─────────────────────────────────────────────
          Text(
            'Order Progress',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          _StatusStepper(currentStatus: order.orderStatus),
          const SizedBox(height: 28),

          // ── Order details ──────────────────────────────────────────────
          Text(
            AppStrings.orderSummary,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  ...order.items.map(
                    (item) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${item.productName} × ${item.quantity}',
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                          ),
                          Text(
                            Formatters.peso(item.subtotal),
                            style:
                                const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Divider(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        AppStrings.total,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        Formatters.peso(order.totalAmount),
                        style: const TextStyle(
                          color: AppColors.priceTag,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 28),

          // ── Customer info ──────────────────────────────────────────────
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _infoRow(context, Icons.person_outline, 'Name',
                      order.customerName),
                  const Divider(height: 20),
                  _infoRow(context, Icons.phone_outlined, 'Phone',
                      Formatters.phone(order.customerPhone)),
                  const Divider(height: 20),
                  _infoRow(context, Icons.payments_outlined, 'Payment',
                      order.paymentMethod.label),
                ],
              ),
            ),
          ),
          const SizedBox(height: 28),

          // ── Back to menu ───────────────────────────────────────────────
          if (order.isCompleted) ...[
            _CompletedBanner(isRefunded: order.paymentStatus == 'refunded'),
            const SizedBox(height: 20),
          ],

          CustomButton(
            label: 'View ${order.paymentMethod.label} E-Receipt',
            icon: Icons.receipt_long_rounded,
            color: order.paymentMethod == PaymentMethod.gcash
                ? AppColors.gcashBlue
                : AppColors.mayaGreen,
            onPressed: () => showDigitalReceiptDialog(
              context,
              order: order,
            ),
          ),
          const SizedBox(height: 12),

          CustomButton(
            label: 'Back to Menu',
            icon: Icons.restaurant_menu_rounded,
            isOutlined: true,
            onPressed: () => Navigator.pushNamedAndRemoveUntil(
              context,
              AppConstants.routeHome,
              (route) => false,
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _infoRow(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.textSecondary),
        const SizedBox(width: 10),
        Expanded(
            child: Text(label,
                style: Theme.of(context).textTheme.bodyMedium)),
        Text(value,
            style: const TextStyle(
                fontWeight: FontWeight.w600, fontSize: 14)),
      ],
    );
  }
}

// ─── Pickup code banner ───────────────────────────────────────────────────────

class _PickupBanner extends StatelessWidget {
  final OrderModel order;
  const _PickupBanner({required this.order});

  @override
  Widget build(BuildContext context) {
    final isReady = order.isReady;
    final isCompleted = order.isCompleted;

    final bannerColor =
        (isReady || isCompleted) ? AppColors.success : AppColors.primary;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
      decoration: BoxDecoration(
        color: bannerColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: bannerColor.withAlpha(80),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            isCompleted
                ? 'Order Completed'
                : isReady
                    ? '🎉  Your order is ready!'
                    : AppStrings.pickupCode,
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 8),
          Text(
            order.pickupCode,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 44,
              fontWeight: FontWeight.bold,
              letterSpacing: 6,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isReady
                ? 'Show this code at the kiosk now!'
                : 'Status: ${order.orderStatus.label}',
            style: TextStyle(
              color: Colors.white.withAlpha(200),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── 5-step status stepper ────────────────────────────────────────────────────

class _StatusStepper extends StatelessWidget {
  final OrderStatus currentStatus;

  const _StatusStepper({required this.currentStatus});

  static const _steps = [
    (status: OrderStatus.pending, label: 'Pending', icon: Icons.hourglass_empty_rounded),
    (status: OrderStatus.accepted, label: 'Accepted', icon: Icons.thumb_up_alt_outlined),
    (status: OrderStatus.preparing, label: 'Preparing', icon: Icons.restaurant_rounded),
    (status: OrderStatus.ready, label: 'Ready!', icon: Icons.notifications_active_rounded),
    (status: OrderStatus.completed, label: 'Completed', icon: Icons.check_circle_rounded),
  ];

  int get _currentIndex =>
      _steps.indexWhere((s) => s.status == currentStatus);

  Color _colorFor(int index) {
    if (index < _currentIndex) return AppColors.success;
    if (index == _currentIndex) {
      return _steps[index].status == OrderStatus.completed
          ? AppColors.statusCompleted
          : AppColors.primary;
    }
    return AppColors.divider;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(_steps.length, (index) {
        final step = _steps[index];
        final isActive = index == _currentIndex;
        final isDone = index < _currentIndex;
        final isFinalCompleted =
            isActive && step.status == OrderStatus.completed;
        final color = _colorFor(index);
        final isLast = index == _steps.length - 1;

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Circle + connector ───────────────────────────────────
              SizedBox(
                width: 36,
                child: Column(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: isDone || isActive
                            ? color
                            : AppColors.surface,
                        shape: BoxShape.circle,
                        border: Border.all(color: color, width: 2),
                      ),
                      child: Icon(
                        isDone ? Icons.check_rounded : step.icon,
                        color: isDone || isActive
                            ? Colors.white
                            : AppColors.textHint,
                        size: 18,
                      ),
                    ),
                    if (!isLast)
                      Expanded(
                        child: Container(
                          width: 2,
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          color: isDone ? AppColors.success : AppColors.divider,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 14),

              // ── Label ────────────────────────────────────────────────
              Padding(
                padding: EdgeInsets.only(
                  top: 8,
                  bottom: isLast ? 0 : 20,
                ),
                child: Text(
                  step.label,
                  style: TextStyle(
                    color: isDone || isFinalCompleted
                        ? AppColors.statusCompleted
                        : isActive
                            ? AppColors.primary
                            : AppColors.textHint,
                    fontWeight:
                        isActive ? FontWeight.bold : FontWeight.normal,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

// ─── Completed banner ─────────────────────────────────────────────────────────

class _CompletedBanner extends StatelessWidget {
  final bool isRefunded;

  const _CompletedBanner({this.isRefunded = false});

  @override
  Widget build(BuildContext context) {
    final bgColor =
        isRefunded ? const Color(0xFFFFEBEE) : const Color(0xFFE8F5E9);
    final accentColor = isRefunded ? AppColors.error : AppColors.success;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accentColor),
      ),
      child: Row(
        children: [
          Icon(
            isRefunded ? Icons.cancel_outlined : Icons.check_circle,
            color: accentColor,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              isRefunded
                  ? 'Order was declined and marked as refunded.'
                  : 'Order completed! Thank you for using Sisig Express.',
              style: TextStyle(
                color: accentColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
