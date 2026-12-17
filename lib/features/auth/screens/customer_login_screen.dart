import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../widgets/auth_portal_view.dart';

class CustomerLoginScreen extends StatelessWidget {
  const CustomerLoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: AuthPortalView(
          heroIcon: Icons.restaurant_menu_rounded,
          signInTitle: AppStrings.appName,
          signInSubtitle: AppStrings.appTagline,
          createTitle: 'Create Customer Account',
          createSubtitle: 'Sign up to order ahead at Sisig Express',
          toggleCreatePrompt: "Don't have an account?",
          googleButtonLabel: 'Continue with Google',
          resetDialogPrompt:
              'Enter your email address and we will send a password reset link.',
          onEmailSignIn: (auth, email, password) =>
              auth.signInCustomerWithEmail(email, password),
          onRegister: (auth, name, email, password) => auth.registerCustomer(
            name: name,
            email: email,
            password: password,
          ),
          onGoogleSignIn: (auth) => auth.signInCustomerWithGoogle(),
          onSuccess: () => Navigator.pushNamedAndRemoveUntil(
            context,
            AppConstants.routeHome,
            (route) => false,
          ),
          footer: TextButton.icon(
            onPressed: () =>
                Navigator.pushNamed(context, AppConstants.routeOwnerLogin),
            icon: const Icon(
              Icons.admin_panel_settings_outlined,
              size: 18,
              color: AppColors.textSecondary,
            ),
            label: const Text(
              'Store Owner? Sign in to Owner Portal',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
