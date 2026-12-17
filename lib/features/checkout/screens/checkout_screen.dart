import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/utils/validators.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/cart_provider.dart';
import '../../../providers/order_provider.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/custom_text_field.dart';
import '../widgets/ewallet_payment_dialogs.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();

  PaymentMethod _selectedPayment = PaymentMethod.gcash;

  @override
  void initState() {
    super.initState();
    final savedName = context.read<AuthProvider>().userName.trim();
    if (savedName.isNotEmpty) {
      _nameCtrl.text = savedName;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;

    final cart = context.read<CartProvider>();
    final orders = context.read<OrderProvider>();
    final auth = context.read<AuthProvider>();
    final customerName = _nameCtrl.text.trim();
    final customerPhone = _phoneCtrl.text.trim();

    // 1. Open simulated GCash / Maya payment UI popup first.
    final paid = await showSimulatedPaymentDialog(
      context,
      method: _selectedPayment,
      amount: cart.totalAmount,
      customerName: customerName,
      customerPhone: customerPhone,
    );
    if (!paid || !mounted) return;

    // 2. Auto-submit the order once simulated payment succeeds.
    final reference = Helpers.generatePaymentReference(_selectedPayment);
    final order = await orders.submitOrder(
      cartItems: cart.items.toList(),
      customerName: customerName,
      customerPhone: customerPhone,
      customerEmail: auth.userEmail,
      paymentMethod: _selectedPayment,
      paymentStatus: 'paid',
      paymentReference: reference,
    );

    if (!mounted) return;

    if (order != null) {
      cart.clear();
      // 3. Show generated GCash / Maya UI receipt immediately after paying.
      await showDigitalReceiptDialog(
        context,
        order: order,
        isPostCheckout: true,
      );
      if (!mounted) return;

      Navigator.pushNamedAndRemoveUntil(
        context,
        AppConstants.routeOrderConfirmation,
        (route) => route.settings.name == AppConstants.routeHome,
        arguments: order,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(orders.error ?? AppStrings.somethingWentWrong),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final isSubmitting = context.watch<OrderProvider>().isSubmitting;

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.checkoutTitle)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Order summary ──────────────────────────────────────────
              _SectionHeader(title: AppStrings.orderSummary),
              const SizedBox(height: 10),
              _OrderSummaryCard(cart: cart),
              const SizedBox(height: 24),

              // ── Customer details ───────────────────────────────────────
              _SectionHeader(title: AppStrings.customerDetails),
              const SizedBox(height: 10),

              CustomTextField(
                label: AppStrings.labelName,
                controller: _nameCtrl,
                validator: Validators.name,
                keyboardType: TextInputType.name,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                prefixIcon: const Icon(Icons.person_outline),
              ),
              const SizedBox(height: 14),

              CustomTextField(
                label: AppStrings.labelPhone,
                controller: _phoneCtrl,
                validator: Validators.phone,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.done,
                prefixIcon: const Icon(Icons.phone_outlined),
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
              const SizedBox(height: 24),

              // ── Payment method ─────────────────────────────────────────
              _SectionHeader(title: AppStrings.paymentMethod),
              const SizedBox(height: 10),
              _PaymentSelector(
                selected: _selectedPayment,
                onChanged: (method) =>
                    setState(() => _selectedPayment = method),
              ),
              const SizedBox(height: 32),

              // ── Total + Place Order ────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppStrings.total,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    Formatters.peso(cart.totalAmount),
                    style: const TextStyle(
                      color: AppColors.priceTag,
                      fontWeight: FontWeight.bold,
                      fontSize: 22,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              CustomButton(
                label: AppStrings.placeOrder,
                onPressed: isSubmitting ? null : _placeOrder,
                isLoading: isSubmitting,
                icon: Icons.check_circle_outline,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Section header ───────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(title, style: Theme.of(context).textTheme.titleLarge);
  }
}

// ─── Order summary card ───────────────────────────────────────────────────────

class _OrderSummaryCard extends StatelessWidget {
  final CartProvider cart;
  const _OrderSummaryCard({required this.cart});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            ...cart.items.map(
              (item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${item.product.name} × ${item.quantity}',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ),
                    Text(
                      Formatters.peso(item.subtotal),
                      style: const TextStyle(fontWeight: FontWeight.w600),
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
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium,
                ),
                Text(
                  Formatters.peso(cart.totalAmount),
                  style: const TextStyle(
                    color: AppColors.priceTag,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Payment method selector ──────────────────────────────────────────────────

class _PaymentSelector extends StatelessWidget {
  final PaymentMethod selected;
  final void Function(PaymentMethod) onChanged;

  const _PaymentSelector({
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: PaymentMethod.values.map((method) {
        final isSelected = selected == method;
        final walletColor = method == PaymentMethod.gcash
            ? AppColors.gcashBlue
            : AppColors.mayaGreen;
        return GestureDetector(
          onTap: () => onChanged(method),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: isSelected
                  ? walletColor.withAlpha(18)
                  : AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? walletColor : AppColors.divider,
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  _iconFor(method),
                  color: isSelected ? walletColor : AppColors.textSecondary,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        method.label,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? walletColor
                              : AppColors.textPrimary,
                        ),
                      ),
                      
                    ],
                  ),
                ),
                if (isSelected)
                  Icon(Icons.check_circle, color: walletColor, size: 22),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  IconData _iconFor(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.gcash:
        return Icons.account_balance_wallet_outlined;
      case PaymentMethod.maya:
        return Icons.credit_card_outlined;
    }
  }
}
