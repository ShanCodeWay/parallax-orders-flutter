import 'package:flutter/material.dart';
import '../../core/theme/app_text_styles.dart';

/// "Label : value" row. Pass [text] for plain text or [child] for a widget.
class LabelValueRow extends StatelessWidget {
  const LabelValueRow({super.key, required this.label, this.text, this.child})
      : assert(text != null || child != null);

  final String label;
  final String? text;
  final Widget? child;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 88, child: Text(label, style: AppTextStyles.detail)),
            SizedBox(width: 14, child: Text(':', style: AppTextStyles.detail)),
            Expanded(child: child ?? Text(text!, style: AppTextStyles.detail)),
          ],
        ),
      );
}