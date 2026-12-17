import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';

/// Shows a confirmation modal before logging out either a customer or owner,
/// then navigates back to [CustomerLoginScreen] with a confirmation banner.
Future<void> confirmAndLogout(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: const Row(
        children: [
          Icon(Icons.logout_rounded, color: AppColors.error, size: 22),
          SizedBox(width: 8),
          Text('Log Out'),
        ],
      ),
      content: const Text('Are you sure you want to log out?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text(AppStrings.cancel),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.error,
            foregroundColor: Colors.white,
            minimumSize: const Size(100, 40),
          ),
          child: const Text(AppStrings.logout),
        ),
      ],
    ),
  );

  if (confirmed == true && context.mounted) {
    final messenger = ScaffoldMessenger.of(context);
    context.read<CartProvider>().clear();
    await context.read<AuthProvider>().logout();
    if (!context.mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      AppConstants.routeCustomerLogin,
      (route) => false,
    );

    messenger.showSnackBar(
      const SnackBar(
        content: Text('You have been logged out.'),
        backgroundColor: AppColors.success,
        duration: Duration(seconds: 2),
      ),
    );
  }
}
