/// A snapshot of one product line saved inside an order document.
/// Stored as a sub-object so the order record is self-contained
/// even if the product is later edited or deleted.
class OrderItemModel {
  final String productId;
  final String productName;
  final double price;
  final int quantity;
  final double subtotal;

  const OrderItemModel({
    required this.productId,
    required this.productName,
    required this.price,
    required this.quantity,
    required this.subtotal,
  });

  Map<String, dynamic> toMap() => {
        'productId': productId,
        'productName': productName,
        'price': price,
        'quantity': quantity,
        'subtotal': subtotal,
      };

  factory OrderItemModel.fromMap(Map<String, dynamic> map) => OrderItemModel(
        productId: map['productId'] as String,
        productName: map['productName'] as String,
        price: (map['price'] as num).toDouble(),
        quantity: map['quantity'] as int,
        subtotal: (map['subtotal'] as num).toDouble(),
      );

  @override
  String toString() =>
      'OrderItemModel($productName x$quantity = ₱$subtotal)';
}
