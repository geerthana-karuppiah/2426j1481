import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../theme/app_spacing.dart';
import '../widgets/safety/school_safe_logo.dart';

/// Animated SchoolSafe splash screen featuring the safety shield logo,
/// brand wordmark, progress indicator, and smooth fade transition into the app.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    this.nextScreen,
    this.onComplete,
    this.displayDuration = const Duration(milliseconds: 2200),
    this.transitionDuration = const Duration(milliseconds: 480),
  });

  /// Destination widget pushed via a smooth fade transition after loading finishes.
  final Widget? nextScreen;

  /// Optional callback invoked when the splash sequence completes (alternative to [nextScreen]).
  final VoidCallback? onComplete;

  /// Total time the splash screen remains visible before transitioning out.
  final Duration displayDuration;

  /// Duration of the fade/scale route transition to [nextScreen].
  final Duration transitionDuration;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  late final Animation<double> _titleFade;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _footerFade;
  late final Animation<double> _progress;
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.displayDuration,
    );

    _logoScale = Tween<double>(begin: 0.72, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.42, curve: Curves.easeOutBack),
      ),
    );
    _logoFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.28, curve: Curves.easeOut),
    );
    _titleFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.24, 0.56, curve: Curves.easeOut),
    );
    _titleSlide = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.24, 0.6, curve: Curves.easeOutCubic),
      ),
    );
    _footerFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.42, 0.72, curve: Curves.easeOut),
    );
    _progress = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.32, 0.96, curve: Curves.easeInOutCubic),
    );

    _controller.forward();

    if (widget.nextScreen != null || widget.onComplete != null) {
      _navigationTimer = Timer(widget.displayDuration, _finishSplash);
    }
  }

  void _finishSplash() {
    if (!mounted) return;

    if (widget.onComplete != null) {
      widget.onComplete!();
      return;
    }

    final target = widget.nextScreen;
    if (target == null) return;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: widget.transitionDuration,
        pageBuilder: (context, animation, secondaryAnimation) => target,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final fade = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          final scale = Tween<double>(begin: 1.02, end: 1.0).animate(fade);
          return FadeTransition(
            opacity: fade,
            child: ScaleTransition(scale: scale, child: child),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.navyDark,
      body: Stack(
        children: [
          // Navy gradient backdrop
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.navyDark,
                  AppColors.navy,
                  AppColors.navyLight,
                ],
              ),
            ),
            child: SizedBox.expand(),
          ),
          // Soft orange top-right accent glow
          Positioned(
            top: -80,
            right: -60,
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.safetyOrange.withValues(alpha: 0.12),
              ),
            ),
          ),
          // Soft white bottom-left accent glow
          Positioned(
            bottom: -100,
            left: -70,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.white.withValues(alpha: 0.05),
              ),
            ),
          ),
          // Foreground content
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Padding(
                  padding: AppSpacing.pagePadding,
                  child: Column(
                children: [
                  const Spacer(flex: 3),
                  FadeTransition(
                    opacity: _logoFade,
                    child: ScaleTransition(
                      scale: _logoScale,
                      child: const SchoolSafeLogo(size: 112, onDark: true),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  FadeTransition(
                    opacity: _titleFade,
                    child: SlideTransition(
                      position: _titleSlide,
                      child: Column(
                        children: [
                          Text.rich(
                            TextSpan(
                              children: [
                                const TextSpan(
                                  text: 'School',
                                  style: TextStyle(color: AppColors.white),
                                ),
                                const TextSpan(
                                  text: 'Safe',
                                  style: TextStyle(color: AppColors.safetyOrange),
                                ),
                              ],
                            ),
                            style: textTheme.displaySmall?.copyWith(
                              fontSize: 36,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.6,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            'Campus Safety & Emergency Hub',
                            style: textTheme.bodyMedium?.copyWith(
                              color: AppColors.white.withValues(alpha: 0.78),
                              letterSpacing: 0.2,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Spacer(flex: 3),
                  FadeTransition(
                    opacity: _footerFade,
                    child: Column(
                      children: [
                        SizedBox(
                          width: 188,
                          child: AnimatedBuilder(
                            animation: _progress,
                            builder: (context, child) {
                              return ClipRRect(
                                borderRadius: AppRadius.badge,
                                child: LinearProgressIndicator(
                                  value: _progress.value,
                                  minHeight: 5,
                                  backgroundColor:
                                      AppColors.white.withValues(alpha: 0.16),
                                  valueColor: const AlwaysStoppedAnimation<Color>(
                                    AppColors.safetyOrange,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              AppIcons.safe,
                              size: AppIconSize.xs,
                              color: AppColors.safetyOrangeLight,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Text(
                              'Preparing offline safety tools...',
                              style: textTheme.labelSmall?.copyWith(
                                color: AppColors.white.withValues(alpha: 0.7),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.lg),
                      ],
                    ),
                  ),
                ],
              ),
            ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
