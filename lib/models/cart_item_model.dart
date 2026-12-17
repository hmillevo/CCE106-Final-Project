import 'product_model.dart';

/// Represents one line-item in the customer's cart.
/// Wraps a [ProductModel] snapshot with a chosen quantity.
class CartItemModel {
  final ProductModel product;
  final int quantity;

  const CartItemModel({
    required this.product,
    required this.quantity,
  });

  /// Computed subtotal for this line-item.
  double get subtotal => product.price * quantity;

  CartItemModel copyWith({
    ProductModel? product,
    int? quantity,
  }) {
    return CartItemModel(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
    );
  }

  /// Snapshot stored inside an order document (Firestore-ready).
  Map<String, dynamic> toOrderSnapshot() => {
        'productId': product.id,
        'productName': product.name,
        'price': product.price,
        'quantity': quantity,
        'subtotal': subtotal,
      };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CartItemModel &&
          runtimeType == other.runtimeType &&
          product.id == other.product.id;

  @override
  int get hashCode => product.id.hashCode;

  @override
  String toString() =>
      'CartItemModel(product: ${product.name}, qty: $quantity, subtotal: $subtotal)';
}
