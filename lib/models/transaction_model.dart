import '../core/constants/app_constants.dart';

/// A financial record created when an order is placed.
/// References the originating order but is stored separately
/// so transaction history survives even if orders are archived.
class TransactionModel {
  final String id;
  final String orderId;
  final String customerName;
  final double amount;
  final PaymentMethod paymentMethod;
  final String paymentStatus; // 'unpaid' | 'paid'
  final String paymentReference;
  final DateTime createdAt;

  const TransactionModel({
    required this.id,
    required this.orderId,
    required this.customerName,
    required this.amount,
    required this.paymentMethod,
    this.paymentStatus = 'unpaid',
    this.paymentReference = '',
    required this.createdAt,
  });

  TransactionModel copyWith({
    String? id,
    String? orderId,
    String? customerName,
    double? amount,
    PaymentMethod? paymentMethod,
    String? paymentStatus,
    String? paymentReference,
    DateTime? createdAt,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      customerName: customerName ?? this.customerName,
      amount: amount ?? this.amount,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paymentReference: paymentReference ?? this.paymentReference,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // ── Serialization ────────────────────────────────────────────────────────
  Map<String, dynamic> toMap() => {
        'id': id,
        'orderId': orderId,
        'customerName': customerName,
        'amount': amount,
        'paymentMethod': paymentMethod.name,
        'paymentStatus': paymentStatus,
        'paymentReference': paymentReference,
        'createdAt': createdAt.toIso8601String(),
      };

  factory TransactionModel.fromMap(Map<String, dynamic> map) =>
      TransactionModel(
        id: map['id'] as String,
        orderId: map['orderId'] as String,
        customerName: map['customerName'] as String,
        amount: (map['amount'] as num).toDouble(),
        paymentMethod:
            PaymentMethod.fromString(map['paymentMethod'] as String),
        paymentStatus: map['paymentStatus'] as String? ?? 'unpaid',
        paymentReference: map['paymentReference'] as String? ?? '',
        createdAt: DateTime.parse(map['createdAt'] as String),
      );

  @override
  String toString() =>
      'TransactionModel(id: $id, order: $orderId, amount: ₱$amount)';
}
