import '../core/constants/app_constants.dart';
import 'order_item_model.dart';

class OrderModel {
  final String id;
  final String customerName;
  final String customerPhone;
  final String customerEmail;   // optional
  final String customerUid;     // anonymous auth UID (empty for pure local)
  final List<OrderItemModel> items;
  final double totalAmount;
  final PaymentMethod paymentMethod;
  final String paymentStatus;   // 'unpaid' | 'paid'
  final String paymentReference; // mock GCash/Maya reference number
  final OrderStatus orderStatus;
  final String pickupCode;
  final DateTime createdAt;

  const OrderModel({
    required this.id,
    required this.customerName,
    required this.customerPhone,
    this.customerEmail = '',
    this.customerUid = '',
    required this.items,
    required this.totalAmount,
    required this.paymentMethod,
    this.paymentStatus = 'unpaid',
    this.paymentReference = '',
    this.orderStatus = OrderStatus.pending,
    required this.pickupCode,
    required this.createdAt,
  });

  // ── Convenience getters ──────────────────────────────────────────────────
  int get itemCount => items.fold(0, (sum, i) => sum + i.quantity);
  bool get isPending => orderStatus == OrderStatus.pending;
  bool get isReady => orderStatus == OrderStatus.ready;
  bool get isCompleted => orderStatus == OrderStatus.completed;

  OrderModel copyWith({
    String? id,
    String? customerName,
    String? customerPhone,
    String? customerEmail,
    String? customerUid,
    List<OrderItemModel>? items,
    double? totalAmount,
    PaymentMethod? paymentMethod,
    String? paymentStatus,
    String? paymentReference,
    OrderStatus? orderStatus,
    String? pickupCode,
    DateTime? createdAt,
  }) {
    return OrderModel(
      id: id ?? this.id,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      customerEmail: customerEmail ?? this.customerEmail,
      customerUid: customerUid ?? this.customerUid,
      items: items ?? this.items,
      totalAmount: totalAmount ?? this.totalAmount,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paymentReference: paymentReference ?? this.paymentReference,
      orderStatus: orderStatus ?? this.orderStatus,
      pickupCode: pickupCode ?? this.pickupCode,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // ── Serialization ────────────────────────────────────────────────────────
  Map<String, dynamic> toMap() => {
        'id': id,
        'customerName': customerName,
        'customerPhone': customerPhone,
        'customerEmail': customerEmail,
        'customerUid': customerUid,
        'items': items.map((i) => i.toMap()).toList(),
        'totalAmount': totalAmount,
        'paymentMethod': paymentMethod.name,
        'paymentStatus': paymentStatus,
        'paymentReference': paymentReference,
        'orderStatus': orderStatus.name,
        'pickupCode': pickupCode,
        'createdAt': createdAt.toIso8601String(),
      };

  factory OrderModel.fromMap(Map<String, dynamic> map) => OrderModel(
        id: map['id'] as String,
        customerName: map['customerName'] as String,
        customerPhone: map['customerPhone'] as String,
        customerEmail: map['customerEmail'] as String? ?? '',
        customerUid: map['customerUid'] as String? ?? '',
        items: (map['items'] as List<dynamic>)
            .map((e) => OrderItemModel.fromMap(e as Map<String, dynamic>))
            .toList(),
        totalAmount: (map['totalAmount'] as num).toDouble(),
        paymentMethod: PaymentMethod.fromString(map['paymentMethod'] as String),
        paymentStatus: map['paymentStatus'] as String? ?? 'unpaid',
        paymentReference: map['paymentReference'] as String? ?? '',
        orderStatus: OrderStatus.fromString(map['orderStatus'] as String),
        pickupCode: map['pickupCode'] as String,
        createdAt: DateTime.parse(map['createdAt'] as String),
      );

  @override
  String toString() =>
      'OrderModel(id: $id, status: ${orderStatus.label}, code: $pickupCode)';
}
