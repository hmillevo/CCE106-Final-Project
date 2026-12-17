class AppStrings {
  AppStrings._();

  // App
  static const String appName = 'Sisig Express';
  static const String appTagline = 'Order ahead. Pick up fast.';

  // Navigation labels
  static const String navHome = 'Home';
  static const String navCart = 'Cart';
  static const String navOrders = 'My Orders';

  // Home screen
  static const String allCategories = 'All';
  static const String menuTitle = 'Our Menu';
  static const String searchHint = 'Search for food...';
  static const String noProductsFound = 'No items found.';
  static const String unavailable = 'Unavailable';

  // Cart
  static const String cartTitle = 'Your Cart';
  static const String cartEmpty = 'Your cart is empty.';
  static const String cartEmptySubtitle = 'Browse the menu and add items.';
  static const String removeItem = 'Remove';
  static const String clearCart = 'Clear Cart';
  static const String subtotal = 'Subtotal';
  static const String total = 'Total';
  static const String proceedToCheckout = 'Proceed to Checkout';

  // Checkout
  static const String checkoutTitle = 'Checkout';
  static const String customerDetails = 'Your Details';
  static const String labelName = 'Full Name';
  static const String labelPhone = 'Mobile Number';
  static const String paymentMethod = 'Payment Method';
  static const String paymentGCash = 'GCash';
  static const String paymentMaya = 'Maya';
  static const String placeOrder = 'Place Order';
  static const String orderSummary = 'Order Summary';

  // Order confirmation
  static const String orderConfirmedTitle = 'Order Placed!';
  static const String orderConfirmedSubtitle =
      'Show this code at the kiosk when your order is ready.';
  static const String pickupCode = 'Pickup Code';
  static const String trackOrder = 'Track Order';

  // Order status
  static const String orderStatusTitle = 'Order Status';
  static const String statusPending = 'Pending';
  static const String statusAccepted = 'Accepted';
  static const String statusPreparing = 'Preparing';
  static const String statusReady = 'Ready for Pickup';
  static const String statusCompleted = 'Completed';

  // Owner auth
  static const String ownerLogin = 'Owner Login';
  static const String labelEmailOwner = 'Email';
  static const String labelPassword = 'Password';
  static const String login = 'Log In';
  static const String forgotPassword = 'Forgot Password?';
  static const String logout = 'Log Out';

  // Owner dashboard
  static const String dashboardTitle = 'Dashboard';
  static const String totalOrdersToday = 'Manage Orders';
  static const String pendingOrders = 'Pending';
  static const String readyOrders = 'Verify';
  static const String revenueToday = "Today's Revenue";

  // Manage screens
  static const String manageProducts = 'Manage Products';
  static const String manageCategories = 'Manage Categories';
  static const String manageOrders = 'Manage Orders';
  static const String manageTransactions = 'Transactions';
  static const String verifyPickup = 'Verify Pickup';

  // Buttons
  static const String accept = 'Accept';
  static const String reject = 'Reject';
  static const String markPreparing = 'Mark Preparing';
  static const String markReady = 'Mark Ready';
  static const String verify = 'Verify';
  static const String cancel = 'Cancel';
  static const String save = 'Save';
  static const String add = 'Add';
  static const String edit = 'Edit';
  static const String delete = 'Delete';
  static const String confirm = 'Confirm';

  // Validation messages
  static const String nameRequired = 'Please enter your name.';
  static const String phoneRequired = 'Please enter your mobile number.';
  static const String phoneInvalid = 'Enter a valid PH mobile number (e.g. 09171234567).';
  static const String emailInvalid = 'Enter a valid email address.';
  static const String passwordRequired = 'Please enter your password.';

  // Errors / generic
  static const String somethingWentWrong = 'Something went wrong. Please try again.';
  static const String noInternetConnection = 'No internet connection.';
}
