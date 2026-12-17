import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/product_model.dart';
import '../../../providers/cart_provider.dart';
import '../../../shared/widgets/product_image.dart';

class ProductDetailsScreen extends StatelessWidget {
  const ProductDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final product = ModalRoute.of(context)!.settings.arguments as ProductModel;
    final cart = context.watch<CartProvider>();
    final qty = cart.quantityOf(product.id);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ── Hero app bar with product image placeholder ─────────────────
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              background: ProductImage(
                imageUrl: product.imageUrl,
                placeholderIconSize: 110,
              ),
            ),
          ),

          // ── Product info ────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name & availability
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          product.name,
                          style: Theme.of(context).textTheme.displaySmall,
                        ),
                      ),
                      if (!product.isAvailable)
                        Container(
                          margin: const EdgeInsets.only(top: 4),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.error.withAlpha(20),
                            borderRadius: BorderRadius.circular(8),
                            border:
                                Border.all(color: AppColors.error, width: 1),
                          ),
                          child: const Text(
                            'Unavailable',
                            style: TextStyle(
                              color: AppColors.error,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Price
                  Text(
                    Formatters.peso(product.price),
                    style: const TextStyle(
                      color: AppColors.priceTag,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Divider
                  const Divider(),
                  const SizedBox(height: 12),

                  // Description
                  Text(
                    'Description',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    product.description.isNotEmpty
                        ? product.description
                        : 'No description available.',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          height: 1.6,
                          color: AppColors.textSecondary,
                        ),
                  ),
                  const SizedBox(height: 32),

                  // ── Quantity stepper & Add to Cart ─────────────────────
                  if (product.isAvailable) ...[
                    _QuantityStepper(
                      product: product,
                      qty: qty,
                      cart: cart,
                    ),
                    const SizedBox(height: 16),
                    if (qty > 0)
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton.icon(
                          onPressed: () => Navigator.pushNamed(
                              context, AppConstants.routeCart),
                          icon: const Icon(Icons.shopping_bag_outlined),
                          label: Text('View Cart (${cart.totalItemCount})'),
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Quantity stepper widget ──────────────────────────────────────────────────

class _QuantityStepper extends StatelessWidget {
  final ProductModel product;
  final int qty;
  final CartProvider cart;

  const _QuantityStepper({
    required this.product,
    required this.qty,
    required this.cart,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Decrement
        _StepBtn(
          icon: Icons.remove,
          enabled: qty > 0,
          onTap: () => cart.removeOne(product.id),
        ),
        const SizedBox(width: 16),

        // Count display
        Expanded(
          child: Container(
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border.all(color: AppColors.cardBorder),
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: qty == 0
                ? const Text(
                    'Add to Cart',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  )
                : Text(
                    '$qty in cart',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
          ),
        ),
        const SizedBox(width: 16),

        // Increment
        _StepBtn(
          icon: Icons.add,
          enabled: qty < AppConstants.maxCartItems,
          onTap: () => cart.addItem(product),
        ),
      ],
    );
  }
}

class _StepBtn extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  const _StepBtn({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: enabled ? AppColors.primary : AppColors.divider,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: Colors.white, size: 26),
      ),
    );
  }
}
