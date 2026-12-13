import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/components/app_loader.dart';
import '../../../shared/components/app_logo.dart';

/// Calls [onFinished] after [duration] so the caller decides where to go next.
class SplashView extends StatefulWidget {
  const SplashView({
    super.key,
    required this.onFinished,
    this.duration = const Duration(milliseconds: 2400),
  });

  final VoidCallback onFinished;
  final Duration duration;

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView>
    with SingleTickerProviderStateMixin {
  static const _splashBackground = Color(0xFFF8FAFC);
  static const _brandName = 'Parallax Orders';
  static const _wordSplitIndex = 8; // Index of space between "Parallax" and "Orders"

  static const _logoInterval = Interval(0.0, 0.40, curve: Curves.easeOutCubic);

  late final AnimationController _controller;
  late final List<String> _letters;
  late final List<Interval> _letterIntervals;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _letters = _brandName.split('');
    _letterIntervals = List.generate(_letters.length, (index) {
      final start = 0.25 + (index / _letters.length) * 0.45;
      final end = (start + 0.30).clamp(0.0, 1.0);
      return Interval(start, end, curve: Curves.easeOutCubic);
    });

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    )..forward();

    _timer = Timer(widget.duration, () {
      if (mounted) widget.onFinished();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primaryWordStyle = AppTextStyles.heading.copyWith(
      fontSize: 32,
      height: 1.15,
      color: AppColors.primaryDark,
      letterSpacing: 0.6,
    );
    final accentWordStyle = AppTextStyles.heading.copyWith(
      fontSize: 32,
      height: 1.15,
      color: AppColors.primaryLight,
      letterSpacing: 0.6,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemStatusBarContrastEnforced: false,
        systemNavigationBarColor: _splashBackground,
        systemNavigationBarIconBrightness: Brightness.dark,
        systemNavigationBarContrastEnforced: false,
      ),
      child: Scaffold(
        backgroundColor: _splashBackground,
        body: SafeArea(
          child: SizedBox(
            width: double.infinity,
            child: Column(
              children: [
                const Spacer(flex: 3),
                AnimatedBuilder(
                  animation: _controller,
                  builder: (_, child) {
                    final t = _logoInterval.transform(_controller.value);
                    return Opacity(
                      opacity: t.clamp(0.0, 1.0),
                      child: Transform.scale(
                        scale: 0.88 + 0.12 * t,
                        child: child,
                      ),
                    );
                  },
                  child: const AppLogo(height: 140, light: false),
                ),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Semantics(
                    label: _brandName,
                    excludeSemantics: true,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: AnimatedBuilder(
                        animation: _controller,
                        builder: (_, __) => Row(
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(_letters.length, (index) {
                            final t = _letterIntervals[index]
                                .transform(_controller.value);
                            final style = index > _wordSplitIndex
                                ? accentWordStyle
                                : primaryWordStyle;

                            return Opacity(
                              opacity: t.clamp(0.0, 1.0),
                              child: Transform.translate(
                                offset: Offset(0, 12 * (1 - t)),
                                child: Text(_letters[index], style: style),
                              ),
                            );
                          }),
                        ),
                      ),
                    ),
                  ),
                ),
                const Spacer(flex: 2),
                const SizedBox(
                  height: 50,
                  width: 50,
                  child: AppLoader(color: AppColors.primaryDark),
                ),
                AppSpacing.gapXl,
                AppSpacing.gapXl,
              ],
            ),
          ),
        ),
      ),
    );
  }
}