import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/transaction_model.dart';
import '../../../providers/order_provider.dart';
import '../../../shared/widgets/empty_state_widget.dart';
import '../widgets/admin_order_card.dart';
import '../widgets/transaction_card.dart';

enum _TxnFilterMode { all, day, month }

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  _TxnFilterMode _filterMode = _TxnFilterMode.all;
  DateTime _selectedDate = DateTime.now();
  final _searchCtrl = TextEditingController();
  bool _isSearching = false;
  String _searchQuery = '';

  @override
  void dispose() {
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

  List<TransactionModel> _applyFilters(
    List<TransactionModel> source,
    OrderProvider orderProvider,
  ) {
    final query = _searchQuery.trim().toLowerCase();
    return source.where((txn) {
      if (query.isNotEmpty) {
        final order = orderProvider.findById(txn.orderId);
        final matchesName = txn.customerName.toLowerCase().contains(query);
        final matchesOrderId = txn.orderId.toLowerCase().contains(query);
        final matchesRef = txn.paymentReference.toLowerCase().contains(query);
        final matchesPickup =
            order != null && order.pickupCode.toLowerCase().contains(query);
        if (!matchesName && !matchesOrderId && !matchesRef && !matchesPickup) {
          return false;
        }
      }

      final dt = txn.createdAt;
      switch (_filterMode) {
        case _TxnFilterMode.all:
          return true;
        case _TxnFilterMode.day:
          return dt.year == _selectedDate.year &&
              dt.month == _selectedDate.month &&
              dt.day == _selectedDate.day;
        case _TxnFilterMode.month:
          return dt.year == _selectedDate.year &&
              dt.month == _selectedDate.month;
      }
    }).toList();
  }

  void _stepDate(int delta) {
    setState(() {
      if (_filterMode == _TxnFilterMode.day) {
        _selectedDate = _selectedDate.add(Duration(days: delta));
      } else if (_filterMode == _TxnFilterMode.month) {
        _selectedDate = DateTime(
          _selectedDate.year,
          _selectedDate.month + delta,
          1,
        );
      }
    });
  }

  Future<void> _pickDate() async {
    if (_filterMode == _TxnFilterMode.day) {
      final picked = await showDatePicker(
        context: context,
        initialDate: _selectedDate,
        firstDate: DateTime(2024),
        lastDate: DateTime(2030),
      );
      if (picked != null && mounted) {
        setState(() => _selectedDate = picked);
      }
    } else if (_filterMode == _TxnFilterMode.month) {
      final picked = await _showMonthYearPicker(_selectedDate);
      if (picked != null && mounted) {
        setState(() => _selectedDate = picked);
      }
    }
  }

  Future<DateTime?> _showMonthYearPicker(DateTime initial) {
    int year = initial.year;
    int month = initial.month;
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];

    return showDialog<DateTime>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Select Month & Year'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left),
                    onPressed: () => setDialogState(() => year--),
                  ),
                  Text(
                    '$year',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right),
                    onPressed: () => setDialogState(() => year++),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: List.generate(12, (idx) {
                  final m = idx + 1;
                  final selected = m == month;
                  return ChoiceChip(
                    label: Text(months[idx]),
                    selected: selected,
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) => setDialogState(() => month = m),
                  );
                }),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text(AppStrings.cancel),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, DateTime(year, month, 1)),
              style: ElevatedButton.styleFrom(minimumSize: const Size(90, 42)),
              child: const Text('Apply'),
            ),
          ],
        ),
      ),
    );
  }

  String get _periodLabel {
    switch (_filterMode) {
      case _TxnFilterMode.all:
        return 'Total Revenue (All Time)';
      case _TxnFilterMode.day:
        return 'Sales • ${Formatters.dateOnly(_selectedDate)}';
      case _TxnFilterMode.month:
        return 'Sales • ${DateFormat('MMMM yyyy').format(_selectedDate)}';
    }
  }

  String get _dateSelectorText {
    if (_filterMode == _TxnFilterMode.day) {
      return Formatters.dateOnly(_selectedDate);
    }
    return DateFormat('MMMM yyyy').format(_selectedDate);
  }

  @override
  Widget build(BuildContext context) {
    final orderProvider = context.watch<OrderProvider>();
    final completedTxns = orderProvider.completedPaidTransactions;
    final filteredTxns = _applyFilters(completedTxns, orderProvider);

    final totalRevenue =
        filteredTxns.fold<double>(0.0, (sum, t) => sum + t.amount);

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
            : const Text(AppStrings.manageTransactions),
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search_rounded),
            tooltip: _isSearching ? 'Close search' : 'Search transactions',
            onPressed: _toggleSearch,
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Filter controls (All / By Day / By Month) ────────────────────
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(25),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              children: [
                Row(
                  children: [
                    _FilterTab(
                      label: 'All',
                      selected: _filterMode == _TxnFilterMode.all,
                      onTap: () =>
                          setState(() => _filterMode = _TxnFilterMode.all),
                    ),
                    const SizedBox(width: 8),
                    _FilterTab(
                      label: 'By Day',
                      selected: _filterMode == _TxnFilterMode.day,
                      onTap: () =>
                          setState(() => _filterMode = _TxnFilterMode.day),
                    ),
                    const SizedBox(width: 8),
                    _FilterTab(
                      label: 'By Month',
                      selected: _filterMode == _TxnFilterMode.month,
                      onTap: () =>
                          setState(() => _filterMode = _TxnFilterMode.month),
                    ),
                  ],
                ),
                if (_filterMode != _TxnFilterMode.all) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.chevron_left_rounded),
                          onPressed: () => _stepDate(-1),
                          visualDensity: VisualDensity.compact,
                        ),
                        Expanded(
                          child: InkWell(
                            onTap: _pickDate,
                            borderRadius: BorderRadius.circular(8),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.calendar_today_rounded,
                                    size: 16,
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    _dateSelectorText,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.chevron_right_rounded),
                          onPressed: () => _stepDate(1),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),

          // ── Dynamic Revenue summary card ─────────────────────────────────
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.success.withAlpha(90)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(30),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.success.withAlpha(30),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    '₱',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: AppColors.success,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _periodLabel,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        Formatters.peso(totalRevenue),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.success,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${filteredTxns.length} order${filteredTxns.length == 1 ? '' : 's'}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          // ── Transaction list (expandable order details) ──────────────────
          Expanded(
            child: filteredTxns.isEmpty
                ? EmptyStateWidget(
                    title: _searchQuery.trim().isNotEmpty
                        ? 'No matching transactions'
                        : _filterMode == _TxnFilterMode.all
                            ? 'No transactions yet'
                            : 'No sales for this period',
                    subtitle: _searchQuery.trim().isNotEmpty
                        ? 'Try another customer name or pickup code.'
                        : _filterMode == _TxnFilterMode.all
                            ? 'Completed orders will appear here.'
                            : 'Try selecting another day or month.',
                    icon: Icons.receipt_long_outlined,
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    itemCount: filteredTxns.length,
                    itemBuilder: (context, index) {
                      final txn = filteredTxns[index];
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
                  ),
          ),
        ],
      ),
    );
  }
}

class _FilterTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : AppColors.background,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.divider,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : AppColors.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}
