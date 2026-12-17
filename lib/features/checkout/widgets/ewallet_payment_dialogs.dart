import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/order_model.dart';



Future<bool> showSimulatedPaymentDialog(
  BuildContext context, {
  required PaymentMethod method,
  required double amount,
  required String customerName,
  required String customerPhone,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => _SimulatedPaymentDialog(
      method: method,
      amount: amount,
      customerName: customerName,
      customerPhone: customerPhone,
    ),
  );
  return result ?? false;
}

/// Opens the generated GCash / Maya UI receipt for [order].
Future<void> showDigitalReceiptDialog(
  BuildContext context, {
  required OrderModel order,
  bool isPostCheckout = false,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: !isPostCheckout,
    builder: (ctx) => _DigitalReceiptDialog(
      order: order,
      isPostCheckout: isPostCheckout,
    ),
  );
}

Color _walletColor(PaymentMethod method) =>
    method == PaymentMethod.gcash ? AppColors.gcashBlue : AppColors.mayaGreen;



class _SimulatedPaymentDialog extends StatefulWidget {
  final PaymentMethod method;
  final double amount;
  final String customerName;
  final String customerPhone;

  const _SimulatedPaymentDialog({
    required this.method,
    required this.amount,
    required this.customerName,
    required this.customerPhone,
  });

  @override
  State<_SimulatedPaymentDialog> createState() =>
      _SimulatedPaymentDialogState();
}

class _SimulatedPaymentDialogState extends State<_SimulatedPaymentDialog> {
  bool _isProcessing = false;

  Future<void> _confirmPay() async {
    setState(() => _isProcessing = true);
    await Future<void>.delayed(const Duration(milliseconds: 1000));
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final brandColor = _walletColor(widget.method);
    final isGcash = widget.method == PaymentMethod.gcash;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Branded E-Wallet Header ──────────────────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            color: brandColor,
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        isGcash ? 'G' : 'M',
                        style: TextStyle(
                          color: brandColor,
                          fontWeight: FontWeight.w900,
                          fontSize: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isGcash ? 'GCash Express Pay' : 'Maya Checkout',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 17,
                            ),
                          ),
                         
                        ],
                      ),
                    ),
                    if (!_isProcessing)
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () => Navigator.pop(context, false),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                  ],
                ),
              ],
            ),
          ),

          // ── Body ─────────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Column(
                    children: [
                      const Text(
                        'AMOUNT TO PAY',
                        style: TextStyle(
                          fontSize: 11,
                          letterSpacing: 1.1,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        Formatters.peso(widget.amount),
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                          color: brandColor,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: Column(
                    children: [
                      _row('Merchant', 'Sisig Express'),
                      const Divider(height: 16),
                      _row('Account Name', widget.customerName),
                      const Divider(height: 16),
                      _row('Mobile No.', Formatters.phone(widget.customerPhone)),
                      const Divider(height: 16),
                      _row('Wallet', widget.method.label),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                 
                const SizedBox(height: 18),
                
                // ── Pay / Cancel buttons ───────────────────────────────────
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _isProcessing ? null : _confirmPay,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: brandColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isProcessing
                        ? const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(width: 10),
                              Text('Processing Payment...'),
                            ],
                          )
                        : Text('Pay ${Formatters.peso(widget.amount)}'),
                  ),
                ),
                if (!_isProcessing) ...[
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
        ),
      ],
    );
  }
}

// ─── Generated Digital E-Receipt Dialog ───────────────────────────────────────

class _DigitalReceiptDialog extends StatelessWidget {
  final OrderModel order;
  final bool isPostCheckout;

  const _DigitalReceiptDialog({
    required this.order,
    required this.isPostCheckout,
  });

  @override
  Widget build(BuildContext context) {
    final brandColor = _walletColor(order.paymentMethod);
    final refNo = order.paymentReference.isNotEmpty
        ? order.paymentReference
        : '${order.paymentMethod == PaymentMethod.gcash ? 'GC' : 'MY'}-${order.pickupCode}';

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Top Success Header ─────────────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              color: brandColor,
              child: Column(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check_rounded,
                      color: brandColor,
                      size: 34,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Payment Successful!',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(45),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${order.paymentMethod.label} Official E-Receipt',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Receipt Body ───────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Text(
                    'TOTAL AMOUNT PAID',
                    style: TextStyle(
                      fontSize: 11,
                      letterSpacing: 1.1,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    Formatters.peso(order.totalAmount),
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: brandColor,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const _DashedDivider(),
                  const SizedBox(height: 14),

                  _receiptRow('Reference No.', refNo, boldValue: true),
                  const SizedBox(height: 8),
                  _receiptRow('Paid To', 'Sisig Express'),
                  const SizedBox(height: 8),
                  _receiptRow('Customer', order.customerName),
                  const SizedBox(height: 8),
                  _receiptRow(
                    'Mobile No.',
                    Formatters.phone(order.customerPhone),
                  ),
                  const SizedBox(height: 8),
                  _receiptRow('Pickup Code', order.pickupCode, boldValue: true),
                  const SizedBox(height: 8),
                  _receiptRow('Order ID', order.id),
                  const SizedBox(height: 8),
                  _receiptRow(
                    'Date & Time',
                    Formatters.dateTime(order.createdAt),
                  ),

                  const SizedBox(height: 14),
                  const _DashedDivider(),
                  const SizedBox(height: 12),

                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'ITEMS ORDERED',
                      style: TextStyle(
                        fontSize: 11,
                        letterSpacing: 0.8,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...order.items.map(
                    (item) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${item.productName} ×${item.quantity}',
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
                    const SizedBox(height: 14),

                  
                    const SizedBox(height: 18),

                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: brandColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        isPostCheckout ? 'Proceed to Pickup Code' : 'Close',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _receiptRow(String label, String value, {bool boldValue = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: boldValue ? FontWeight.bold : FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

class _DashedDivider extends StatelessWidget {
  const _DashedDivider();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const dashWidth = 6.0;
        const dashSpace = 4.0;
        final count = (constraints.maxWidth / (dashWidth + dashSpace)).floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(
            count,
            (_) => Container(
              width: dashWidth,
              height: 1,
              color: AppColors.divider,
            ),
          ),
        );
      },
    );
  }
}
