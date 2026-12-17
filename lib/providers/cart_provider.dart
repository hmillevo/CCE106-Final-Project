import 'package:flutter/foundation.dart';
import '../models/cart_item_model.dart';
import '../models/product_model.dart';
import '../core/constants/app_constants.dart';

/// Manages the customer's in-memory shopping cart.
/// Survives the session; cleared after order is placed.
class CartProvider extends ChangeNotifier {
  final List<CartItemModel> _items = [];

  // ── Getters ───────────────────────────────────────────────────────────────

  List<CartItemModel> get items => List.unmodifiable(_items);

  bool get isEmpty => _items.isEmpty;
  bool get isNotEmpty => _items.isNotEmpty;

  int get totalItemCount =>
      _items.fold(0, (sum, item) => sum + item.quantity);

  double get totalAmount =>
      _items.fold(0.0, (sum, item) => sum + item.subtotal);

  /// Returns the quantity of a product currently in the cart (0 if absent).
  int quantityOf(String productId) {
    try {
      return _items.firstWhere((i) => i.product.id == productId).quantity;
    } catch (_) {
      return 0;
    }
  }

  bool contains(String productId) =>
      _items.any((i) => i.product.id == productId);

  // ── Mutations ─────────────────────────────────────────────────────────────

  /// Adds one unit of [product] to the cart, or increments if already present.
  void addItem(ProductModel product) {
    if (!product.isAvailable) return;

    final index = _items.indexWhere((i) => i.product.id == product.id);
    if (index >= 0) {
      final current = _items[index].quantity;
      if (current >= AppConstants.maxCartItems) return;
      _items[index] = _items[index].copyWith(quantity: current + 1);
    } else {
      _items.add(CartItemModel(product: product, quantity: 1));
    }
    notifyListeners();
  }

  /// Decrements quantity by 1; removes the item if quantity reaches 0.
  void removeOne(String productId) {
    final index = _items.indexWhere((i) => i.product.id == productId);
    if (index < 0) return;

    final current = _items[index].quantity;
    if (current <= 1) {
      _items.removeAt(index);
    } else {
      _items[index] = _items[index].copyWith(quantity: current - 1);
    }
    notifyListeners();
  }

  /// Completely removes a line-item regardless of quantity.
  void removeItem(String productId) {
    _items.removeWhere((i) => i.product.id == productId);
    notifyListeners();
  }

  /// Resets the cart to empty (called after a successful order submission).
  void clear() {
    _items.clear();
    notifyListeners();
  }
}
