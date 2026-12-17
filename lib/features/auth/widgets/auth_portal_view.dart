import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/validators.dart';
import '../../../providers/auth_provider.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/custom_text_field.dart';

/// Shared email/password + registration + forgot-password + Google Sign-In
/// layout used by both [CustomerLoginScreen] and [OwnerLoginScreen].
class AuthPortalView extends StatefulWidget {
  final IconData heroIcon;
  final String signInTitle;
  final String signInSubtitle;
  final String createTitle;
  final String createSubtitle;
  final String toggleCreatePrompt;
  final String googleButtonLabel;
  final String resetDialogPrompt;
  final Future<String?> Function(AuthProvider auth, String email, String password)
      onEmailSignIn;
  final Future<String?> Function(
      AuthProvider auth, String name, String email, String password) onRegister;
  final Future<bool> Function(AuthProvider auth) onGoogleSignIn;
  final VoidCallback onSuccess;
  final Widget? footer;

  const AuthPortalView({
    super.key,
    required this.heroIcon,
    required this.signInTitle,
    required this.signInSubtitle,
    required this.createTitle,
    required this.createSubtitle,
    required this.toggleCreatePrompt,
    required this.googleButtonLabel,
    required this.resetDialogPrompt,
    required this.onEmailSignIn,
    required this.onRegister,
    required this.onGoogleSignIn,
    required this.onSuccess,
    this.footer,
  });

  @override
  State<AuthPortalView> createState() => _AuthPortalViewState();
}

class _AuthPortalViewState extends State<AuthPortalView> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();

  bool _isCreateMode = false;
  bool _obscure = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;
  String? _loginError;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmPassCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _loginError = null;
    });

    final auth = context.read<AuthProvider>();
    final err = _isCreateMode
        ? await widget.onRegister(
            auth,
            _nameCtrl.text,
            _emailCtrl.text,
            _passCtrl.text,
          )
        : await widget.onEmailSignIn(
            auth,
            _emailCtrl.text,
            _passCtrl.text,
          );

    if (!mounted) return;
    if (err == null) {
      widget.onSuccess();
    } else {
      setState(() {
        _isLoading = false;
        _loginError = err;
      });
    }
  }

  Future<void> _signInWithGoogle() async {
    setState(() {
      _isLoading = true;
      _loginError = null;
    });

    final auth = context.read<AuthProvider>();
    final success = await widget.onGoogleSignIn(auth);
    if (!mounted) return;
    if (success) {
      widget.onSuccess();
    } else {
      setState(() {
        _isLoading = false;
        _loginError = auth.errorMessage;
      });
    }
  }

  Future<void> _showForgotPasswordDialog() async {
    final resetEmailCtrl = TextEditingController(text: _emailCtrl.text.trim());
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(AppStrings.forgotPassword),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.resetDialogPrompt,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: resetEmailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: AppStrings.labelEmailOwner,
                prefixIcon: Icon(Icons.email_outlined),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(AppStrings.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Send Link'),
          ),
        ],
      ),
    );
    final email = resetEmailCtrl.text.trim();
    resetEmailCtrl.dispose();

    if (confirmed == true && mounted) {
      final err =
          await context.read<AuthProvider>().sendPasswordResetEmail(email);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(err ?? 'Password reset link sent to $email.'),
          backgroundColor: err == null ? AppColors.success : AppColors.error,
        ),
      );
    }
  }

  void _toggleMode() {
    setState(() {
      _isCreateMode = !_isCreateMode;
      _loginError = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.accentLight, AppColors.background],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0.0, 0.35],
        ),
      ),
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            children: [
              // ── Brand Logo ───────────────────────────────────────────────
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, Color(0xFFFF5252)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.accent, width: 2.5),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withAlpha(55),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Icon(
                  widget.heroIcon,
                  color: Colors.white,
                  size: 46,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                _isCreateMode ? widget.createTitle : widget.signInTitle,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 24,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                _isCreateMode ? widget.createSubtitle : widget.signInSubtitle,
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),

              // ── Auth Form Card ───────────────────────────────────────────
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.cardBorder),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(38),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      if (_isCreateMode) ...[
                        CustomTextField(
                          label: AppStrings.labelName,
                          controller: _nameCtrl,
                          validator: Validators.name,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          prefixIcon: const Icon(Icons.person_outline),
                        ),
                        const SizedBox(height: 14),
                      ],
                      CustomTextField(
                        label: AppStrings.labelEmailOwner,
                        controller: _emailCtrl,
                        validator: Validators.requiredEmail,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        prefixIcon: const Icon(Icons.email_outlined),
                      ),
                      const SizedBox(height: 14),
                      CustomTextField(
                        label: AppStrings.labelPassword,
                        controller: _passCtrl,
                        validator: Validators.password,
                        obscureText: _obscure,
                        textInputAction: _isCreateMode
                            ? TextInputAction.next
                            : TextInputAction.done,
                        onFieldSubmitted: _isCreateMode ? null : (_) => _submit(),
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(_obscure
                              ? Icons.visibility_off
                              : Icons.visibility),
                          onPressed: () =>
                              setState(() => _obscure = !_obscure),
                        ),
                      ),
                      if (_isCreateMode) ...[
                        const SizedBox(height: 14),
                        CustomTextField(
                          label: 'Confirm Password',
                          controller: _confirmPassCtrl,
                          validator: (val) {
                            if (val == null || val.isEmpty) {
                              return 'Please confirm your password.';
                            }
                            if (val != _passCtrl.text) {
                              return 'Passwords do not match.';
                            }
                            return null;
                          },
                          obscureText: _obscureConfirm,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _submit(),
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            icon: Icon(_obscureConfirm
                                ? Icons.visibility_off
                                : Icons.visibility),
                            onPressed: () => setState(
                                () => _obscureConfirm = !_obscureConfirm),
                          ),
                        ),
                      ],
                      if (!_isCreateMode)
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed:
                                _isLoading ? null : _showForgotPasswordDialog,
                            child: const Text(
                              AppStrings.forgotPassword,
                              style: TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        )
                      else
                        const SizedBox(height: 14),
                      if (_loginError != null) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.error.withAlpha(15),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.error),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.error_outline,
                                  color: AppColors.error, size: 18),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _loginError!,
                                  style: const TextStyle(
                                    color: AppColors.error,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],
                      CustomButton(
                        label:
                            _isCreateMode ? 'Create Account' : AppStrings.login,
                        icon: _isCreateMode
                            ? Icons.person_add_alt_1_rounded
                            : Icons.login_rounded,
                        onPressed: _isLoading ? null : _submit,
                        isLoading: _isLoading,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          const Expanded(child: Divider()),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              'OR',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const Expanded(child: Divider()),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: OutlinedButton(
                          onPressed: _isLoading ? null : _signInWithGoogle,
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            side: const BorderSide(
                              color: AppColors.divider,
                              width: 1.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 22,
                                height: 22,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Color(0xFF4285F4),
                                ),
                                alignment: Alignment.center,
                                child: const Text(
                                  'G',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                widget.googleButtonLabel,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _isCreateMode
                                ? 'Already have an account?'
                                : widget.toggleCreatePrompt,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                          TextButton(
                            onPressed: _isLoading ? null : _toggleMode,
                            child: Text(
                              _isCreateMode
                                  ? AppStrings.login
                                  : 'Create Account',
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              if (widget.footer != null) ...[
                const SizedBox(height: 16),
                widget.footer!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
