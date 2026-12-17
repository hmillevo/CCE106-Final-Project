import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../models/order_model.dart';
import '../../../models/transaction_model.dart';
import '../../../providers/order_provider.dart';
import '../../../shared/widgets/empty_state_widget.dart';
import '../widgets/admin_order_card.dart';
import '../widgets/transaction_card.dart';

class ManageOrdersScreen extends StatefulWidget {
  const ManageOrdersScreen({super.key});

  @override
  State<ManageOrdersScreen> createState() => _ManageOrdersScreenState();
}

class _ManageOrdersScreenState extends State<ManageOrdersScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;
  final _searchCtrl = TextEditingController();
  bool _isSearching = false;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) {
        _searchCtrl.clear();
        _searchQuery = '';
      }
    });
  }

  bool _matchesOrder(OrderModel o) {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return true;
    return o.customerName.toLowerCase().contains(q) ||
        o.pickupCode.toLowerCase().contains(q) ||
        o.paymentReference.toLowerCase().contains(q);
  }

  bool _matchesTxn(TransactionModel t, OrderProvider provider) {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return true;
    final order = provider.findById(t.orderId);
    return t.customerName.toLowerCase().contains(q) ||
        t.orderId.toLowerCase().contains(q) ||
        t.paymentReference.toLowerCase().contains(q) ||
        (order != null && order.pickupCode.toLowerCase().contains(q));
  }

  @override
  Widget build(BuildContext context) {
    final orderProvider = context.watch<OrderProvider>();
    final allOrders = orderProvider.allOrdersSorted;

    final activeOrders = allOrders
        .where((o) => o.orderStatus != OrderStatus.completed)
        .where(_matchesOrder)
        .toList();
    final readyOrders = allOrders
        .where((o) => o.orderStatus == OrderStatus.ready)
        .where(_matchesOrder)
        .toList();
    final doneTransactions = orderProvider.completedPaidTransactions
        .where((t) => _matchesTxn(t, orderProvider))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                controller: _searchCtrl,
                autofocus: true,
                onChanged: (v) => setState(() => _searchQuery = v),
                style: const TextStyle(color: Colors.white, fontSize: 16),
                cursorColor: AppColors.accentBright,
                decoration: const InputDecoration(
                  hintText: 'Search name, PK code, or ref...',
                  hintStyle: TextStyle(color: Colors.white70, fontSize: 15),
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
              )
            : const Text(AppStrings.manageOrders),
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search_rounded),
            tooltip: _isSearching ? 'Close search' : 'Search orders',
            onPressed: _toggleSearch,
          ),
        ],
        bottom: TabBar(
          controller: _tabCtrl,
          indicatorColor: AppColors.accentBright,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: [
            Tab(text: 'Active (${activeOrders.length})'),
            Tab(text: 'Ready (${readyOrders.length})'),
            Tab(text: 'Done (${doneTransactions.length})'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          _OrderList(
            orders: activeOrders,
            emptyTitle: _searchQuery.isNotEmpty
                ? 'No matching active orders'
                : 'No active orders',
            emptySubtitle: _searchQuery.isNotEmpty
                ? 'Try another name or pickup code.'
                : 'New orders will appear here.',
            emptyIcon: Icons.inbox_outlined,
            orderProvider: orderProvider,
          ),
          _OrderList(
            orders: readyOrders,
            emptyTitle: _searchQuery.isNotEmpty
                ? 'No matching ready orders'
                : 'No orders ready',
            emptySubtitle: _searchQuery.isNotEmpty
                ? 'Try another name or pickup code.'
                : 'Orders marked ready will appear here.',
            emptyIcon: Icons.notifications_none_rounded,
            orderProvider: orderProvider,
          ),
          _DoneTransactionList(
            transactions: doneTransactions,
            orderProvider: orderProvider,
            isFiltered: _searchQuery.isNotEmpty,
          ),
        ],
      ),
    );
  }
}

class _DoneTransactionList extends StatelessWidget {
  final List<TransactionModel> transactions;
  final OrderProvider orderProvider;
  final bool isFiltered;

  const _DoneTransactionList({
    required this.transactions,
    required this.orderProvider,
    required this.isFiltered,
  });

  @override
  Widget build(BuildContext context) {
    if (transactions.isEmpty) {
      return EmptyStateWidget(
        title: isFiltered ? 'No matching completed orders' : 'No completed orders',
        subtitle: isFiltered
            ? 'Try another name or pickup code.'
            : 'Completed orders appear here.',
        icon: Icons.check_circle_outline,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: transactions.length,
      itemBuilder: (context, index) {
        final txn = transactions[index];
        final order = orderProvider.findById(txn.orderId);
        if (order != null) {
          return AdminOrderCard(
            order: order,
            onStatusChange: (_) {},
            showDate: true,
          );
        }
        return TransactionCard(transaction: txn);
      },
    );
  }
}

class _OrderList extends StatelessWidget {
  final List<OrderModel> orders;
  final String emptyTitle;
  final String emptySubtitle;
  final IconData emptyIcon;
  final OrderProvider orderProvider;

  const _OrderList({
    required this.orders,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.emptyIcon,
    required this.orderProvider,
  });

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      return EmptyStateWidget(
        title: emptyTitle,
        subtitle: emptySubtitle,
        icon: emptyIcon,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final order = orders[index];
        return AdminOrderCard(
          order: order,
          onStatusChange: (newStatus) {
            orderProvider.updateStatus(order.id, newStatus);

            final msg = switch (newStatus) {
              OrderStatus.accepted => 'Order accepted',
              OrderStatus.preparing => 'Marked as preparing',
              OrderStatus.ready => 'Marked ready for pickup!',
              OrderStatus.completed => 'Order completed',
              _ => 'Status updated',
            };

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(msg),
                backgroundColor: AppColors.success,
                duration: const Duration(seconds: 2),
              ),
            );
          },
          onVerifyPickup: () {
            Navigator.pushNamed(
              context,
              AppConstants.routePickupVerification,
              arguments: order,
            );
          },
          onReject: () {
            orderProvider.rejectOrder(order.id);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Order rejected & excluded from revenue'),
                backgroundColor: AppColors.error,
                duration: Duration(seconds: 2),
              ),
            );
          },
        );
      },
    );
  }
}
