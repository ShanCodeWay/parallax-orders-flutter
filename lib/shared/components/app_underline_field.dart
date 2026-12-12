import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

/// Underline-style text field. Optional leading icon, optional label above,
/// and a show/hide toggle when [isPassword] is true.
class AppUnderlineField extends StatefulWidget {
  const AppUnderlineField({
    super.key,
    required this.controller,
    this.hint,
    this.label,
    this.prefixIcon,
    this.isPassword = false,
    this.keyboardType,
    this.textInputAction,
    this.validator,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String? hint;
  final String? label;
  final IconData? prefixIcon;
  final bool isPassword;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onSubmitted;

  @override
  State<AppUnderlineField> createState() => _AppUnderlineFieldState();
}

class _AppUnderlineFieldState extends State<AppUnderlineField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    const line = UnderlineInputBorder(borderSide: BorderSide(color: AppColors.grey));

    final field = TextFormField(
      controller: widget.controller,
      obscureText: widget.isPassword && _obscure,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      validator: widget.validator,
      onFieldSubmitted: widget.onSubmitted,
      style: AppTextStyles.body,
      decoration: InputDecoration(
        hintText: widget.hint,
        hintStyle: AppTextStyles.body.copyWith(color: AppColors.hint),
        filled: false,
        prefixIcon: widget.prefixIcon == null
            ? null
            : Icon(widget.prefixIcon, color: AppColors.grey),
        prefixIconConstraints: const BoxConstraints(minWidth: 44),
        suffixIcon: widget.isPassword
            ? IconButton(
                icon: Icon(
                  _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  color: AppColors.grey,
                  size: 20,
                ),
                onPressed: () => setState(() => _obscure = !_obscure),
              )
            : null,
        border: line,
        enabledBorder: line,
        focusedBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: AppColors.primary, width: 2)),
        errorBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: AppColors.error)),
        focusedErrorBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: AppColors.error, width: 2)),
        errorStyle: AppTextStyles.detail.copyWith(fontSize: 12, color: AppColors.error),
      ),
    );

    if (widget.label == null) return field;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label!, style: AppTextStyles.detail),
        AppSpacing.gapXs,
        field,
      ],
    );
  }
}