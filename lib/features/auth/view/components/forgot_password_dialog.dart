import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/components/app_button.dart';
import '../../../../shared/components/app_underline_field.dart';
import '../../repository/auth_repository.dart';
import '../../viewmodel/forgot_password_viewmodel.dart';

class ForgotPasswordDialog extends StatefulWidget {
  const ForgotPasswordDialog({super.key, this.initialEmail = ''});

  final String initialEmail;

  static Future<void> show(BuildContext context, {String initialEmail = ''}) =>
      showDialog<void>(
        context: context,
        builder: (_) => ChangeNotifierProvider(
          create: (_) => ForgotPasswordViewModel(AuthRepository()),
          child: ForgotPasswordDialog(initialEmail: initialEmail),
        ),
      );

  @override
  State<ForgotPasswordDialog> createState() => _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends State<ForgotPasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _email =
      TextEditingController(text: widget.initialEmail);

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final vm = context.read<ForgotPasswordViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final ok = await vm.submit(_email.text);
    if (!ok) return; // the error is shown inside the dialog

    navigator.pop();
    messenger.showSnackBar(const SnackBar(
      content: Text('Reset instructions sent. Please check your email.'),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ForgotPasswordViewModel>();

    return Dialog(
      backgroundColor: AppColors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Forgot password?', style: AppTextStyles.title),
              AppSpacing.gapSm,
              Text(
                "Enter your email and we'll send you instructions to reset your password",
                style: AppTextStyles.detail,
              ),
              AppSpacing.gapLg,
              AppUnderlineField(
                controller: _email,
                label: 'Email',
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                validator: Validators.email,
                onSubmitted: (_) => _submit(),
              ),
              if (vm.errorMessage != null) ...[
                AppSpacing.gapSm,
                Text(vm.errorMessage!,
                    style: AppTextStyles.detail.copyWith(color: AppColors.error)),
              ],
              AppSpacing.gapLg,
              AppButton(label: 'Submit', onPressed: _submit, isLoading: vm.isLoading),
            ],
          ),
        ),
      ),
    );
  }
}
