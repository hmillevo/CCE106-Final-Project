import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/formatters.dart';
import '../../../providers/cart_provider.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/empty_state_widget.dart';
import '../widgets/cart_item_card.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.cartTitle),
        actions: [
          if (cart.isNotEmpty)
            TextButton(
              onPressed: () => _confirmClear(context, cart),
              child: const Text(
                AppStrings.clearCart,
                style: TextStyle(color: Colors.white),
              ),
            ),
        ],
      ),
      body: cart.isEmpty
          ? const EmptyStateWidget(
              title: AppStrings.cartEmpty,
              subtitle: AppStrings.cartEmptySubtitle,
              icon: Icons.shopping_bag_outlined,
            )
          : Column(
              children: [
                // ── Item list ──────────────────────────────────────────────
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    itemCount: cart.items.length,
                    itemBuilder: (_, index) =>
                        CartItemCard(item: cart.items[index]),
                  ),
                ),

                // ── Order summary panel ────────────────────────────────────
                _OrderSummaryPanel(cart: cart),
              ],
            ),
    );
  }

  Future<void> _confirmClear(BuildContext context, CartProvider cart) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear Cart'),
        content:
            const Text('Remove all items from your cart?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              AppStrings.clearCart,
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) cart.clear();
  }
}

// ─── Order summary + checkout button ─────────────────────────────────────────

class _OrderSummaryPanel extends StatelessWidget {
  final CartProvider cart;

  const _OrderSummaryPanel({required this.cart});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(20),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: AppColors.divider,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Subtotal row
          _summaryRow(
            label: '${AppStrings.subtotal} (${cart.totalItemCount} items)',
            value: Formatters.peso(cart.totalAmount),
            context: context,
          ),

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(),
          ),

          // Total row
          _summaryRow(
            label: AppStrings.total,
            value: Formatters.peso(cart.totalAmount),
            context: context,
            isTotal: true,
          ),

          const SizedBox(height: 20),

          // Checkout button
          CustomButton(
            label: AppStrings.proceedToCheckout,
            icon: Icons.arrow_forward_rounded,
            onPressed: () =>
                Navigator.pushNamed(context, AppConstants.routeCheckout),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow({
    required String label,
    required String value,
    required BuildContext context,
    bool isTotal = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: isTotal
              ? Theme.of(context).textTheme.titleMedium
              : Theme.of(context).textTheme.bodyLarge,
        ),
        Text(
          value,
          style: isTotal
              ? const TextStyle(
                  color: AppColors.priceTag,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                )
              : Theme.of(context).textTheme.bodyLarge,
        ),
      ],
    );
  }
}
