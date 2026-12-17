import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../widgets/auth_portal_view.dart';

class OwnerLoginScreen extends StatelessWidget {
  const OwnerLoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text(AppStrings.ownerLogin)),
      body: AuthPortalView(
        heroIcon: Icons.admin_panel_settings_rounded,
        signInTitle: 'Owner Portal',
        signInSubtitle: 'Sign in to manage Sisig Express',
        createTitle: 'Create Owner Account',
        createSubtitle: 'Register an admin account for Sisig Express',
        toggleCreatePrompt: "Don't have an owner account?",
        googleButtonLabel: 'Sign in with Google',
        resetDialogPrompt:
            'Enter your owner email address and we will send a password reset link.',
        onEmailSignIn: (auth, email, password) =>
            auth.signInOwnerWithEmail(email, password),
        onRegister: (auth, name, email, password) => auth.registerOwner(
          name: name,
          email: email,
          password: password,
        ),
        onGoogleSignIn: (auth) => auth.signInOwnerWithGoogle(),
        onSuccess: () => Navigator.pushNamedAndRemoveUntil(
          context,
          AppConstants.routeOwnerDashboard,
          (route) => false,
        ),
      ),
    );
  }
}
