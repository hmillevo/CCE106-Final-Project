import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/formatters.dart';
import '../../../providers/order_provider.dart';
import '../../../shared/widgets/logout_dialog.dart';
import '../widgets/dashboard_analytics.dart';
import '../widgets/dashboard_card.dart';

class OwnerDashboardScreen extends StatelessWidget {
  const OwnerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrderProvider>();

    final today = DateTime.now();
    final todayOrders = orders.orders.where((o) {
      final d = o.createdAt;
      return d.year == today.year &&
          d.month == today.month &&
          d.day == today.day;
    }).toList();

    final activeCount = orders.activeOrders.length;
    final pendingCount =
        todayOrders.where((o) => o.orderStatus == OrderStatus.pending).length;
    final readyCount =
        todayOrders.where((o) => o.orderStatus == OrderStatus.ready).length;
    final completedCount = orders.completedPaidTransactions.where((t) {
      final d = t.createdAt;
      return d.year == today.year &&
          d.month == today.month &&
          d.day == today.day;
    }).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.dashboardTitle),
        automaticallyImplyLeading: false,
        
          leading: IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: AppStrings.logout,
            onPressed: () => confirmAndLogout(context),
          ),
        
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Greeting ─────────────────────────────────────────────────
            Text(
              'Good ${_greeting()}, Owner 👋',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 4),
            Text(
              Formatters.dateOnly(today),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),

            // ── Stats grid ────────────────────────────────────────────────
            Text(
              "Today's Overview",
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            GridView.count(
              padding: EdgeInsets.zero,
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.15,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                DashboardCard(
                  label: AppStrings.totalOrdersToday,
                  value: '$activeCount',
                  icon: Icons.receipt_long_outlined,
                  color: AppColors.primary,
                  onTap: () => Navigator.pushNamed(
                      context, AppConstants.routeManageOrders),
                ),
                DashboardCard(
                  label: AppStrings.pendingOrders,
                  value: '$pendingCount',
                  icon: Icons.hourglass_empty_rounded,
                  color: AppColors.statusPending,
                  onTap: () => Navigator.pushNamed(
                      context, AppConstants.routeManageOrders),
                ),
                DashboardCard(
                  label: AppStrings.readyOrders,
                  value: '$readyCount',
                  icon: Icons.qr_code_scanner_rounded,
                  color: AppColors.statusReady,
                  onTap: () => Navigator.pushNamed(
                      context, AppConstants.routePickupVerification),
                ),
                DashboardCard(
                  label: AppStrings.manageTransactions,
                  value: '$completedCount',
                  icon: Icons.receipt_outlined,
                  color: AppColors.info,
                  onTap: () => Navigator.pushNamed(
                      context, AppConstants.routeManageTransactions),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // ── Analytics section ──────────────────────────────────────────
            DashboardAnalytics(
              completedOrders: orders.completedOrders,
              completedTransactions: orders.completedPaidTransactions,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'morning';
    if (hour < 17) return 'afternoon';
    return 'evening';
  }
}
