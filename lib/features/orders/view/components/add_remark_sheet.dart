import 'package:flutter/material.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/components/app_button.dart';
import '../../../../shared/components/app_text_field.dart';
import '../../viewmodel/order_details_viewmodel.dart';

/// Bottom sheet for writing a new remark. The ViewModel is passed in
/// because a modal sheet does not inherit the dialog's Provider.
Future<void> showAddRemarkSheet(BuildContext context, OrderDetailsViewModel vm) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _AddRemarkSheet(vm: vm),
    );

class _AddRemarkSheet extends StatefulWidget {
  const _AddRemarkSheet({required this.vm});

  final OrderDetailsViewModel vm;

  @override
  State<_AddRemarkSheet> createState() => _AddRemarkSheetState();
}

class _AddRemarkSheetState extends State<_AddRemarkSheet> {
  final _controller = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_controller.text.trim().isEmpty) return;
    setState(() => _saving = true);
    final ok = await widget.vm.addRemark(_controller.text);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop();
    } else {
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not add the remark. Please try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.screenPadding,
          AppSpacing.lg,
          AppSpacing.screenPadding,
          MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Add Remark', style: AppTextStyles.title),
            AppSpacing.gapMd,
            AppTextField(
              controller: _controller,
              hint: 'Write a remark...',
              maxLines: 3,
            ),
            AppSpacing.gapLg,
            AppButton(label: 'Save', onPressed: _save, isLoading: _saving),
          ],
        ),
      );
}