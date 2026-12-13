import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/asset_paths.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/components/app_asset_icon.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/app_checkbox_row.dart';
import '../../../shared/components/app_logo.dart';
import '../../../shared/components/app_text_link.dart';
import '../../../shared/components/app_underline_field.dart';
import '../viewmodel/login_viewmodel.dart';
import 'components/forgot_password_dialog.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key, required this.onLoggedIn});

  /// Called after a successful login (the caller decides where to navigate).
  final VoidCallback onLoggedIn;

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void initState() {
    super.initState();
    final vm = context.read<LoginViewModel>();
    vm.init().then((_) {
      if (mounted) _email.text = vm.initialEmail;
    });
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final vm = context.read<LoginViewModel>();
    final ok = await vm.login(_email.text, _password.text);
    if (!mounted) return;

    if (ok) {
      widget.onLoggedIn();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(vm.errorMessage ?? 'Login failed.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<LoginViewModel>();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemStatusBarContrastEnforced: false,
      ),
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.formPadding,
              vertical: 24,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 24),
                  const Center(
                    child: AppLogo(height: 110, light: false),
                  ),
                  const SizedBox(height: 16),
                  Text.rich(
                    TextSpan(
                      style: AppTextStyles.heading.copyWith(letterSpacing: 0.4),
                      children: const [
                        TextSpan(
                          text: 'Parallax ',
                          style: TextStyle(color: AppColors.primaryDark),
                        ),
                        TextSpan(
                          text: 'Orders',
                          style: TextStyle(color: AppColors.primaryLight),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Sign in to continue',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.detail.copyWith(color: AppColors.grey),
                  ),
                  const SizedBox(height: 36),
                  AppUnderlineField(
                    controller: _email,
                    hint: 'Enter your email',
                    prefixIcon: Icons.mail_outline,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    validator: Validators.email,
                  ),
                  AppSpacing.gapLg,
                  AppUnderlineField(
                    controller: _password,
                    hint: 'Enter your password',
                    prefixIcon: Icons.lock,
                    isPassword: true,
                    textInputAction: TextInputAction.done,
                    validator: Validators.password,
                    onSubmitted: (_) => _submit(),
                  ),
                  AppSpacing.gapMd,
                  AppCheckboxRow(
                    label: 'Remember Me',
                    value: vm.rememberMe,
                    onChanged: vm.toggleRememberMe,
                  ),
                  AppSpacing.gapMd,
                  AppButton(
                    label: 'Log In',
                    onPressed: _submit,
                    isLoading: vm.isLoading,
                  ),
                  AppSpacing.gapSm,
                  AppTextLink(
                    label: 'Forgot password?',
                    onTap: () => ForgotPasswordDialog.show(
                      context,
                      initialEmail: _email.text,
                    ),
                  ),
                  AppSpacing.gapLg,
                  const Center(
                    child: AppAssetIcon(
                      path: AssetPaths.loginIllustration,
                      size: 220,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}