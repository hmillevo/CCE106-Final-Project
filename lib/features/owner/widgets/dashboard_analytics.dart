import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/order_model.dart';
import '../../../models/transaction_model.dart';

/// Analytics section rendered below the 4 quick-action cards on [OwnerDashboardScreen].
class DashboardAnalytics extends StatelessWidget {
  final List<OrderModel> completedOrders;
  final List<TransactionModel> completedTransactions;

  const DashboardAnalytics({
    super.key,
    required this.completedOrders,
    required this.completedTransactions,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final yesterdayStart = todayStart.subtract(const Duration(days: 1));

    final todayTransactions = completedTransactions
        .where((t) => _isSameDay(t.createdAt, todayStart))
        .toList();
    final yesterdayTransactions = completedTransactions
        .where((t) => _isSameDay(t.createdAt, yesterdayStart))
        .toList();

    final todayRevenue =
        todayTransactions.fold<double>(0.0, (sum, t) => sum + t.amount);
    final yesterdayRevenue =
        yesterdayTransactions.fold<double>(0.0, (sum, t) => sum + t.amount);
    final avgOrder = todayTransactions.isEmpty
        ? 0.0
        : todayRevenue / todayTransactions.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Analytics',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),

        // 1. Today's Revenue Card
        _TodayRevenueCard(
          todayRevenue: todayRevenue,
          yesterdayRevenue: yesterdayRevenue,
          todayCount: todayTransactions.length,
          avgOrder: avgOrder,
        ),
        const SizedBox(height: 14),

        // 2. Top Selling Items
        _TopSellingItemsCard(completedOrders: completedOrders),
        const SizedBox(height: 14),

        // 3. 7-Day Sales Bar Chart
        _WeeklySalesChart(
          completedTransactions: completedTransactions,
          todayStart: todayStart,
        ),
      ],
    );
  }

  static bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

// ─── 1. Today's Revenue Card ──────────────────────────────────────────────────

class _TodayRevenueCard extends StatelessWidget {
  final double todayRevenue;
  final double yesterdayRevenue;
  final int todayCount;
  final double avgOrder;

  const _TodayRevenueCard({
    required this.todayRevenue,
    required this.yesterdayRevenue,
    required this.todayCount,
    required this.avgOrder,
  });

  @override
  Widget build(BuildContext context) {
    final String comparisonLabel;
    final Color comparisonColor;
    if (yesterdayRevenue == 0 && todayRevenue == 0) {
      comparisonLabel = 'No sales recorded yet';
      comparisonColor = Colors.white70;
    } else if (yesterdayRevenue == 0) {
      comparisonLabel = 'Up from ₱0 yesterday';
      comparisonColor = AppColors.accentLight;
    } else {
      final pct = ((todayRevenue - yesterdayRevenue) / yesterdayRevenue) * 100;
      final sign = pct >= 0 ? '+' : '';
      comparisonLabel = '$sign${pct.toStringAsFixed(0)}% vs yesterday';
      comparisonColor = pct >= 0 ? AppColors.accentLight : Colors.white70;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, Color(0xFFD32F2F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withAlpha(55),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Today's Revenue",
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(30),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  comparisonLabel,
                  style: TextStyle(
                    color: comparisonColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            Formatters.peso(todayRevenue),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _miniStat('Completed Orders', '$todayCount'),
              const SizedBox(width: 24),
              _miniStat('Avg. Order Value', Formatters.peso(avgOrder)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _miniStat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 11),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.accent,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}

// ─── 2. 7-Day Sales Bar Chart ─────────────────────────────────────────────────

class _WeeklySalesChart extends StatelessWidget {
  final List<TransactionModel> completedTransactions;
  final DateTime todayStart;

  const _WeeklySalesChart({
    required this.completedTransactions,
    required this.todayStart,
  });

  @override
  Widget build(BuildContext context) {
    final dayFormat = DateFormat('E');
    final days = List.generate(7, (i) {
      final date = todayStart.subtract(Duration(days: 6 - i));
      final total = completedTransactions
          .where((t) =>
              t.createdAt.year == date.year &&
              t.createdAt.month == date.month &&
              t.createdAt.day == date.day)
          .fold<double>(0.0, (sum, t) => sum + t.amount);
      return (
        label: dayFormat.format(date),
        total: total,
        isToday: i == 6,
      );
    });

    final maxVal = days.fold<double>(
        0.0, (max, d) => d.total > max ? d.total : max);
    final weekTotal = days.fold<double>(0.0, (sum, d) => sum + d.total);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Last 7 Days Sales',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                Text(
                  Formatters.peso(weekTotal),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 140,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: days.map((d) {
                  final ratio = maxVal > 0 ? (d.total / maxVal) : 0.0;
                  final barHeight = maxVal > 0 ? (ratio * 84).clamp(6.0, 84.0) : 6.0;
                  return Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (d.total > 0)
                          Text(
                            '₱${d.total.toStringAsFixed(0)}',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: d.isToday
                                  ? AppColors.primary
                                  : AppColors.textSecondary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          )
                        else
                          const SizedBox(height: 13),
                        const SizedBox(height: 4),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          width: 22,
                          height: d.total > 0 ? barHeight : 6,
                          decoration: BoxDecoration(
                            color: d.total == 0
                                ? AppColors.divider
                                : d.isToday
                                    ? AppColors.primary
                                    : AppColors.accent,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          d.label,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: d.isToday
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: d.isToday
                                ? AppColors.primary
                                : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── 3. Top Selling Items ─────────────────────────────────────────────────────

class _TopSellingItemsCard extends StatelessWidget {
  final List<OrderModel> completedOrders;

  const _TopSellingItemsCard({required this.completedOrders});

  @override
  Widget build(BuildContext context) {
    final Map<String, ({String name, int qty, double revenue})> totals = {};
    for (final order in completedOrders) {
      for (final item in order.items) {
        final existing = totals[item.productName];
        if (existing == null) {
          totals[item.productName] = (
            name: item.productName,
            qty: item.quantity,
            revenue: item.subtotal,
          );
        } else {
          totals[item.productName] = (
            name: item.productName,
            qty: existing.qty + item.quantity,
            revenue: existing.revenue + item.subtotal,
          );
        }
      }
    }

    final ranked = totals.values.toList()
      ..sort((a, b) => b.qty.compareTo(a.qty));
    final top = ranked.take(5).toList();
    final maxQty = top.isNotEmpty ? top.first.qty : 1;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Top Selling Items',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 12),
            if (top.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'Complete orders to see your best-selling items.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              )
            else
              ...top.asMap().entries.map((entry) {
                final rank = entry.key + 1;
                final item = entry.value;
                final progress = item.qty / maxQty;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 22,
                            height: 22,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: rank == 1
                                  ? AppColors.accent
                                  : AppColors.accentLight,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '$rank',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              item.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13.5,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            '${item.qty} sold  •  ${Formatters.peso(item.revenue)}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 6,
                          backgroundColor: AppColors.divider,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            rank == 1 ? AppColors.primary : AppColors.accent,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}






