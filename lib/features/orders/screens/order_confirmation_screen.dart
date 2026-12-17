import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/order_model.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../checkout/widgets/ewallet_payment_dialogs.dart';

class OrderConfirmationScreen extends StatelessWidget {
  const OrderConfirmationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final order =
        ModalRoute.of(context)!.settings.arguments as OrderModel;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(AppStrings.orderConfirmedTitle),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 8),

            // ── Success icon ───────────────────────────────────────────────
            Container(
              width: 90,
              height: 90,
              decoration: const BoxDecoration(
                color: AppColors.success,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_rounded,
                color: Colors.white,
                size: 54,
              ),
            ),
            const SizedBox(height: 20),

            Text(
              AppStrings.orderConfirmedTitle,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              AppStrings.orderConfirmedSubtitle,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),

            // ── Pickup code card ───────────────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 24),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withAlpha(80),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Text(
                    AppStrings.pickupCode,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    order.pickupCode,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 6,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Show this code at the kiosk',
                    style: TextStyle(
                      color: Colors.white.withAlpha(180),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // ── Order details card ─────────────────────────────────────────
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _detailRow(
                      context,
                      icon: Icons.receipt_long_outlined,
                      label: 'Order ID',
                      value: order.id,
                    ),
                    const Divider(height: 20),
                    _detailRow(
                      context,
                      icon: Icons.person_outline,
                      label: 'Name',
                      value: order.customerName,
                    ),
                    const Divider(height: 20),
                    _detailRow(
                      context,
                      icon: Icons.payments_outlined,
                      label: 'Payment',
                      value: order.paymentMethod.label,
                    ),
                    const Divider(height: 20),
                    _detailRow(
                      context,
                      icon: Icons.shopping_bag_outlined,
                      label: 'Items',
                      value: '${order.itemCount} item${order.itemCount == 1 ? '' : 's'}',
                    ),
                    const Divider(height: 20),
                    _detailRow(
                      context,
                      leading: const SizedBox(
                        width: 20,
                        child: Center(
                          child: Text(
                            '₱',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                      label: 'Total',
                      value: Formatters.peso(order.totalAmount),
                      valueColor: AppColors.priceTag,
                    ),
                    const Divider(height: 20),
                    _detailRow(
                      context,
                      icon: Icons.access_time_outlined,
                      label: 'Order placed at',
                      value: Formatters.dateTime(order.createdAt),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),

            // ── Track order ────────────────────────────────────────────────
            CustomButton(
              label: AppStrings.trackOrder,
              icon: Icons.radar_rounded,
              onPressed: () => Navigator.pushNamed(
                context,
                AppConstants.routeOrderStatus,
                arguments: order,
              ),
            ),
            const SizedBox(height: 12),

            // ── View E-Receipt ─────────────────────────────────────────────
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

            // ── Back to menu ───────────────────────────────────────────────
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
      ),
    );
  }

  Widget _detailRow(
    BuildContext context, {
    IconData? icon,
    Widget? leading,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Row(
      children: [
        leading ?? Icon(icon, size: 20, color: AppColors.textSecondary),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: valueColor ?? AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
