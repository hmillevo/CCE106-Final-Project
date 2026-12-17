import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/order_model.dart';
import '../../../providers/order_provider.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/custom_text_field.dart';
import '../../../shared/widgets/empty_state_widget.dart';

class PickupVerificationScreen extends StatefulWidget {
  const PickupVerificationScreen({super.key});

  @override
  State<PickupVerificationScreen> createState() =>
      _PickupVerificationScreenState();
}

class _PickupVerificationScreenState extends State<PickupVerificationScreen> {
  final _codeCtrl = TextEditingController();
  bool _isVerifying = false;
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    // If navigated with an order argument, pre-fill the code.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final arg = ModalRoute.of(context)?.settings.arguments;
      if (arg is OrderModel) {
        _codeCtrl.text = arg.pickupCode;
      }
    });
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    final code = _codeCtrl.text.trim();
    if (code.isEmpty) {
      setState(() => _errorMsg = 'Please enter a pickup code.');
      return;
    }

    setState(() {
      _isVerifying = true;
      _errorMsg = null;
    });

    // Simulate brief delay
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;

    final orderProvider = context.read<OrderProvider>();
    final order = orderProvider.findByPickupCode(code);

    if (order == null) {
      setState(() {
        _isVerifying = false;
        _errorMsg = 'No order found with this code.';
      });
      return;
    }

    if (order.orderStatus != OrderStatus.ready) {
      setState(() {
        _isVerifying = false;
        _errorMsg =
            'Order is "${order.orderStatus.label}". Only "Ready for Pickup" orders can be verified.';
      });
      return;
    }

    final success = orderProvider.verifyAndComplete(order.id, code);

    setState(() => _isVerifying = false);

    if (success) {
      _showSuccessDialog(order);
    } else {
      setState(() => _errorMsg = 'Verification failed. Code mismatch.');
    }
  }

  void _showSuccessDialog(OrderModel order) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: AppColors.success,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_rounded,
                  color: Colors.white, size: 44),
            ),
            const SizedBox(height: 20),
            const Text(
              'Pickup Verified!',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              '${order.customerName}\n${order.pickupCode}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              Formatters.peso(order.totalAmount),
              style: const TextStyle(
                color: AppColors.priceTag,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  _codeCtrl.clear();
                },
                child: const Text('Done'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final orderProvider = context.watch<OrderProvider>();
    final readyOrders = orderProvider.orders
        .where((o) => o.orderStatus == OrderStatus.ready)
        .toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.verifyPickup)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Code input ───────────────────────────────────────────────
            Text(
              'Enter Pickup Code',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(
              'Type or scan the code shown on the customer\'s device.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),

            CustomTextField(
              label: 'Pickup Code',
              hint: 'e.g. PK-4821',
              controller: _codeCtrl,
              textCapitalization: TextCapitalization.characters,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _verify(),
              prefixIcon:
                  const Icon(Icons.qr_code_scanner_rounded),
            ),

            // ── Error message ────────────────────────────────────────────
            if (_errorMsg != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.error.withAlpha(15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.error),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline,
                        color: AppColors.error, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _errorMsg!,
                        style: const TextStyle(
                          color: AppColors.error,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),

            CustomButton(
              label: AppStrings.verify,
              icon: Icons.verified_rounded,
              onPressed: _isVerifying ? null : _verify,
              isLoading: _isVerifying,
              color: AppColors.success,
            ),
            const SizedBox(height: 32),

            // ── Ready orders queue ───────────────────────────────────────
            Text(
              'Orders Ready for Pickup',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 14),

            if (readyOrders.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 16),
                child: EmptyStateWidget(
                  title: 'No orders waiting',
                  subtitle:
                      'Orders marked "Ready for Pickup" will appear here.',
                  icon: Icons.check_circle_outline,
                ),
              )
            else
              ...readyOrders.map(
                (order) => _ReadyOrderTile(
                  order: order,
                  onTap: () {
                    _codeCtrl.text = order.pickupCode;
                  },
                ),
              ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

// ─── Ready order tile ─────────────────────────────────────────────────────────

class _ReadyOrderTile extends StatelessWidget {
  final OrderModel order;
  final VoidCallback onTap;

  const _ReadyOrderTile({required this.order, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
            color: AppColors.statusReady.withAlpha(80), width: 1.5),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: AppColors.statusReady.withAlpha(20),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              order.pickupCode.split('-').last,
              style: const TextStyle(
                color: AppColors.statusReady,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ),
        title: Text(
          order.customerName,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${order.itemCount} item${order.itemCount == 1 ? '' : 's'}  •  ${Formatters.peso(order.totalAmount)}',
          style: const TextStyle(
              color: AppColors.textSecondary, fontSize: 12),
        ),
        trailing: Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.statusReady,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            order.pickupCode,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}
