import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// Double-chevron button: down = show more, up = go back.
class ScrollHintButton extends StatelessWidget {
  const ScrollHintButton({super.key, required this.onTap, this.up = false});

  final VoidCallback onTap;
  final bool up;

  @override
  Widget build(BuildContext context) => IconButton(
        onPressed: onTap,
        icon: Icon(
          up ? Icons.keyboard_double_arrow_up : Icons.keyboard_double_arrow_down,
          color: AppColors.primaryDark,
        ),
      );
}