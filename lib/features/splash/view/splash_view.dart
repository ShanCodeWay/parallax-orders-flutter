import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/components/app_loader.dart';
import '../../../shared/components/app_logo.dart';

/// Loading page: merchant logo on the brand gradient.
/// Calls [onFinished] after [duration] so the caller decides where to go next.
class SplashView extends StatefulWidget {
  const SplashView({
    super.key,
    required this.onFinished,
    this.duration = const Duration(seconds: 2),
  });

  final VoidCallback onFinished;
  final Duration duration;

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.duration, () {
      if (mounted) widget.onFinished();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Container(
          width: double.infinity,
          decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
          child: SafeArea(
            child: Column(
              children: [
                const Spacer(flex: 3),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 800),
                  curve: Curves.easeOut,
                  builder: (_, value, child) => Opacity(
                    opacity: value,
                    child: Transform.scale(scale: 0.9 + 0.1 * value, child: child),
                  ),
                  child: const AppLogo(height: 72, light: true),
                ),
                const Spacer(flex: 2),
                const SizedBox(
                  height: 32,
                  width: 32,
                  child: AppLoader(color: AppColors.white),
                ),
                AppSpacing.gapXl,
                AppSpacing.gapXl,
              ],
            ),
          ),
        ),
      );
}