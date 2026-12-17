import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/cart_item_model.dart';
import '../models/order_item_model.dart';
import '../models/order_model.dart';
import '../models/transaction_model.dart';
import '../core/constants/app_constants.dart';
import '../core/utils/helpers.dart';

/// Manages all placed orders and transactions synced with Cloud Firestore.
class OrderProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<OrderModel> _orders = [];
  List<TransactionModel> _transactions = [];
  bool _isSubmitting = false;
  String? _error;

  StreamSubscription<User?>? _authSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _ordersSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _txnsSub;

  OrderProvider() {
    _authSub = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null) {
        _listenToFirestore();
      } else {
        _ordersSub?.cancel();
        _txnsSub?.cancel();
        _orders = [];
        _transactions = [];
        notifyListeners();
      }
    });
  }

  void _listenToFirestore() {
    _ordersSub?.cancel();
    _txnsSub?.cancel();

    _ordersSub = _firestore
        .collection('orders')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen(
      (snapshot) {
        _orders = snapshot.docs
            .map((doc) => OrderModel.fromMap(doc.data()))
            .toList();
        notifyListeners();
      },
      onError: (e) {
        debugPrint('Firestore orders stream error: $e');
      },
    );

    _txnsSub = _firestore
        .collection('transactions')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen(
      (snapshot) {
        _transactions = snapshot.docs
            .map((doc) => TransactionModel.fromMap(doc.data()))
            .toList();
        notifyListeners();
      },
      onError: (e) {
        debugPrint('Firestore transactions stream error: $e');
      },
    );
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _ordersSub?.cancel();
    _txnsSub?.cancel();
    super.dispose();
  }

  // ── Getters ───────────────────────────────────────────────────────────────

  List<OrderModel> get orders => List.unmodifiable(_orders);
  List<TransactionModel> get transactions => List.unmodifiable(_transactions);
  bool get isSubmitting => _isSubmitting;
  String? get error => _error;

  /// Orders that are still active (not completed).
  List<OrderModel> get activeOrders => _orders
      .where((o) => o.orderStatus != OrderStatus.completed)
      .toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  /// All orders newest-first.
  List<OrderModel> get allOrdersSorted =>
      [..._orders]..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  /// Orders placed by [uid] newest-first (for customer My Orders screen).
  List<OrderModel> ordersForCustomer(String uid) {
    if (uid.isEmpty) return [];
    return _orders.where((o) => o.customerUid == uid).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  /// Paid transactions sorted newest-first.
  List<TransactionModel> get paidTransactions => _transactions
      .where((t) => t.paymentStatus == 'paid')
      .toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  /// Completed & paid transactions sorted newest-first (matches Transactions screen).
  List<TransactionModel> get completedPaidTransactions => paidTransactions
      .where((txn) {
        final order = findById(txn.orderId);
        return order == null || order.orderStatus == OrderStatus.completed;
      })
      .toList();

  /// Completed & paid orders that still have an active paid transaction,
  /// sorted newest-first (for item-level analytics).
  List<OrderModel> get completedOrders {
    final paidOrderIds = paidTransactions.map((t) => t.orderId).toSet();
    return _orders
        .where((o) =>
            o.orderStatus == OrderStatus.completed &&
            o.paymentStatus == 'paid' &&
            paidOrderIds.contains(o.id))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  OrderModel? findById(String id) {
    try {
      return _orders.firstWhere((o) => o.id == id);
    } catch (_) {
      return null;
    }
  }

  OrderModel? findByPickupCode(String code) {
    try {
      return _orders.firstWhere(
        (o) => o.pickupCode.toUpperCase() == code.trim().toUpperCase(),
      );
    } catch (_) {
      return null;
    }
  }

  // ── Submit order ──────────────────────────────────────────────────────────

  /// Creates an [OrderModel] from cart items + customer details and saves to Firestore.
  /// Returns the new order on success, null on failure.
  Future<OrderModel?> submitOrder({
    required List<CartItemModel> cartItems,
    required String customerName,
    required String customerPhone,
    String customerEmail = '',
    required PaymentMethod paymentMethod,
    String paymentStatus = 'paid',
    String paymentReference = '',
  }) async {
    _isSubmitting = true;
    _error = null;
    notifyListeners();

    try {
      final orderId = Helpers.generateOrderId();
      final pickupCode = Helpers.generatePickupCode();
      final now = DateTime.now();
      final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
      final ref = paymentReference.isNotEmpty
          ? paymentReference
          : Helpers.generatePaymentReference(paymentMethod);

      final items = cartItems
          .map(
            (c) => OrderItemModel(
              productId: c.product.id,
              productName: c.product.name,
              price: c.product.price,
              quantity: c.quantity,
              subtotal: c.subtotal,
            ),
          )
          .toList();

      final total = cartItems.fold(0.0, (acc, c) => acc + c.subtotal);

      final order = OrderModel(
        id: orderId,
        customerName: customerName,
        customerPhone: customerPhone,
        customerEmail: customerEmail,
        customerUid: uid,
        items: items,
        totalAmount: total,
        paymentMethod: paymentMethod,
        paymentStatus: paymentStatus,
        paymentReference: ref,
        orderStatus: OrderStatus.pending,
        pickupCode: pickupCode,
        createdAt: now,
      );

      final txn = TransactionModel(
        id: 'TXN-$orderId',
        orderId: orderId,
        customerName: customerName,
        amount: total,
        paymentMethod: paymentMethod,
        paymentStatus: paymentStatus,
        paymentReference: ref,
        createdAt: now,
      );

      await _firestore.collection('orders').doc(order.id).set(order.toMap());
      await _firestore
          .collection('transactions')
          .doc(txn.id)
          .set(txn.toMap());

      _isSubmitting = false;
      notifyListeners();
      return order;
    } on FirebaseException catch (e) {
      debugPrint('Firestore submitOrder error [${e.code}]: ${e.message}');
      _error = switch (e.code) {
        'permission-denied' =>
          'Firestore permission denied. Check your Firestore Rules in Firebase Console.',
        'unavailable' =>
          'Cannot reach Firestore. Check your internet connection or Firestore setup.',
        _ => 'Order failed (${e.code}): ${e.message ?? 'Please try again.'}',
      };
      _isSubmitting = false;
      notifyListeners();
      return null;
    } catch (e) {
      debugPrint('submitOrder error: $e');
      _error = 'Failed to place order: $e';
      _isSubmitting = false;
      notifyListeners();
      return null;
    }
  }

  // ── Status updates (Owner actions) ────────────────────────────────────────

  Future<void> updateStatus(String orderId, OrderStatus newStatus) async {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index >= 0) {
      _orders[index] = _orders[index].copyWith(orderStatus: newStatus);
      notifyListeners();
    }
    try {
      await _firestore
          .collection('orders')
          .doc(orderId)
          .update({'orderStatus': newStatus.name});
    } catch (e) {
      debugPrint('Failed to update order status in Firestore: $e');
    }
  }

  /// Called by owner when rejecting a pending order — removes it from active
  /// queue and marks payment as `'refunded'` so it is excluded from revenue.
  Future<void> rejectOrder(String orderId) async {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index >= 0) {
      _orders[index] = _orders[index].copyWith(
        orderStatus: OrderStatus.completed,
        paymentStatus: 'refunded',
      );
    }

    final txnId = 'TXN-$orderId';
    final txnIndex = _transactions.indexWhere((t) => t.orderId == orderId);
    if (txnIndex >= 0) {
      _transactions[txnIndex] =
          _transactions[txnIndex].copyWith(paymentStatus: 'refunded');
    }
    notifyListeners();

    try {
      await _firestore.collection('orders').doc(orderId).update({
        'orderStatus': OrderStatus.completed.name,
        'paymentStatus': 'refunded',
      });
      await _firestore
          .collection('transactions')
          .doc(txnId)
          .update({'paymentStatus': 'refunded'});
    } catch (e) {
      debugPrint('Failed to reject order in Firestore: $e');
    }
  }

  /// Called by owner after verifying pickup code — marks order Completed & Paid.
  /// Returns true on success, false if code doesn't match.
  bool verifyAndComplete(String orderId, String enteredCode) {
    final order = findById(orderId);
    if (order == null) return false;

    if (order.pickupCode.toUpperCase() != enteredCode.trim().toUpperCase()) {
      return false;
    }

    updateStatus(orderId, OrderStatus.completed);

    final txnId = 'TXN-$orderId';
    final txnIndex = _transactions.indexWhere((t) => t.orderId == orderId);
    if (txnIndex >= 0) {
      _transactions[txnIndex] =
          _transactions[txnIndex].copyWith(paymentStatus: 'paid');
    }

    _firestore
        .collection('transactions')
        .doc(txnId)
        .update({'paymentStatus': 'paid'}).catchError(
            (e) => debugPrint('Failed to update transaction in Firestore: $e'));

    notifyListeners();
    return true;
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
