import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';

// Providers
import 'providers/auth_provider.dart';
import 'providers/product_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/order_provider.dart';

// Screens — Shared
import 'shared/screens/splash_screen.dart';

// Screens — Auth
import 'features/auth/screens/customer_login_screen.dart';
import 'features/auth/screens/owner_login_screen.dart';

// Screens — Customer
import 'features/home/screens/home_screen.dart';
import 'features/product_details/screens/product_details_screen.dart';
import 'features/cart/screens/cart_screen.dart';
import 'features/checkout/screens/checkout_screen.dart';
import 'features/orders/screens/order_confirmation_screen.dart';
import 'features/orders/screens/order_status_screen.dart';
import 'features/orders/screens/my_orders_screen.dart';

// Screens — Owner
import 'features/owner/screens/owner_dashboard_screen.dart';
import 'features/owner/screens/manage_orders_screen.dart';
import 'features/owner/screens/transactions_screen.dart';
import 'features/pickup/screens/pickup_verification_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  runApp(const PickMeUpApp());
}

class PickMeUpApp extends StatelessWidget {
  const PickMeUpApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
      ],
      child: MaterialApp(
        title: 'Sisig Express',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        initialRoute: AppConstants.routeSplash,
        routes: {
          // ── Shared ──────────────────────────────────────────────────────
          AppConstants.routeSplash: (_) => const SplashScreen(),
          AppConstants.routeCustomerLogin: (_) => const CustomerLoginScreen(),

          // ── Customer ────────────────────────────────────────────────────
          AppConstants.routeHome: (_) => const HomeScreen(),
          AppConstants.routeProductDetails: (_) =>
              const ProductDetailsScreen(),
          AppConstants.routeCart: (_) => const CartScreen(),
          AppConstants.routeCheckout: (_) => const CheckoutScreen(),
          AppConstants.routeOrderConfirmation: (_) =>
              const OrderConfirmationScreen(),
          AppConstants.routeOrderStatus: (_) => const OrderStatusScreen(),
          AppConstants.routeMyOrders: (_) => const MyOrdersScreen(),

          // ── Owner ───────────────────────────────────────────────────────
          AppConstants.routeOwnerLogin: (_) => const OwnerLoginScreen(),
          AppConstants.routeOwnerDashboard: (_) =>
              const OwnerDashboardScreen(),
          AppConstants.routeManageOrders: (_) =>
              const ManageOrdersScreen(),
          AppConstants.routeManageTransactions: (_) =>
              const TransactionsScreen(),
          AppConstants.routePickupVerification: (_) =>
              const PickupVerificationScreen(),
        },
      ),
    );
  }
}
