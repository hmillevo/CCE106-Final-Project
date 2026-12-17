/// App-wide constants: enums, limits, and configuration values.
/// No Firebase / external service references at this stage.
library;

// ─── Order status ───────────────────────────────────────────────────────────

enum OrderStatus {
  pending,
  accepted,
  preparing,
  ready,
  completed;

  String get label {
    switch (this) {
      case OrderStatus.pending:
        return 'Pending';
      case OrderStatus.accepted:
        return 'Accepted';
      case OrderStatus.preparing:
        return 'Preparing';
      case OrderStatus.ready:
        return 'Ready for Pickup';
      case OrderStatus.completed:
        return 'Completed';
    }
  }

  /// Parse from a plain string stored in Firestore / local state.
  static OrderStatus fromString(String value) {
    return OrderStatus.values.firstWhere(
      (s) => s.name == value,
      orElse: () => OrderStatus.pending,
    );
  }
}

// ─── Payment method ──────────────────────────────────────────────────────────

enum PaymentMethod {
  gcash,
  maya;

  String get label {
    switch (this) {
      case PaymentMethod.gcash:
        return 'GCash';
      case PaymentMethod.maya:
        return 'Maya';
    }
  }

  static PaymentMethod fromString(String value) {
    return PaymentMethod.values.firstWhere(
      (p) => p.name == value,
      orElse: () => PaymentMethod.gcash,
    );
  }
}

// ─── Pickup code ─────────────────────────────────────────────────────────────

class AppConstants {
  AppConstants._();

  /// Length of the numeric portion of the pickup code (e.g. PK-4821).
  static const int pickupCodeLength = 4;
  static const String pickupCodePrefix = 'PK';

  /// Maximum items allowed in a single order.
  static const int maxCartItems = 20;

  /// Currency symbol used throughout the app.
  static const String currencySymbol = '₱';

  /// Minimum order amount (in pesos).
  static const double minimumOrderAmount = 0;

  /// Placeholder image URL used before real assets are loaded.
  static const String placeholderImageUrl =
      'https://via.placeholder.com/200x200.png?text=Food';

  // Route names (used by Navigator)
  static const String routeSplash = '/';
  static const String routeCustomerLogin = '/customer-login';
  static const String routeHome = '/home';
  static const String routeProductDetails = '/product-details';
  static const String routeCart = '/cart';
  static const String routeCheckout = '/checkout';
  static const String routeOrderConfirmation = '/order-confirmation';
  static const String routeOrderStatus = '/order-status';
  static const String routeOwnerLogin = '/owner-login';
  static const String routeOwnerDashboard = '/owner-dashboard';
  static const String routeManageProducts = '/manage-products';
  static const String routeManageCategories = '/manage-categories';
  static const String routeManageOrders = '/manage-orders';
  static const String routeManageTransactions = '/manage-transactions';
  static const String routePickupVerification = '/pickup-verification';
  static const String routeMyOrders = '/my-orders';
  static const String routeOwnerSettings = '/owner-settings';
}
