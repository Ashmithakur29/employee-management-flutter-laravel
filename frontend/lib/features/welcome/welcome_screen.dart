// The animated welcome screen (SPEC.md, section 6.1).
//
// The animation, step by step (total 1.8 seconds):
//   0.00 - 0.35  the logo pops in (fades in and grows)
//   0.15 - 0.60  the team icon grows inside the logo
//   0.35 - 1.00  name, description and button slide up one by one
//
// Accessibility: if the device asks for reduced motion (an operating
// system setting), everything is shown at once and nothing moves.

import 'package:flutter/material.dart';

import 'package:employee_management/core/constants/app_strings.dart';
import 'package:employee_management/core/theme/app_theme.dart';
import 'package:employee_management/core/widgets/staffboard_logo.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key, required this.nextScreen});

  /// The screen opened by the "View team" button.
  final Widget nextScreen;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

// SingleTickerProviderStateMixin gives this screen a "ticker": a clock that
// ticks once per frame and drives the AnimationController.
class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  /// Plays once: the entrance animation (0.0 -> 1.0).
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  bool _reduceMotion = false;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // MediaQuery can only be read here or in build(), not in initState().
    // _started makes sure the animation is only started once.
    if (_started) return;
    _started = true;

    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (_reduceMotion) {
      _intro.value = 1; // jump straight to the end: everything visible
    } else {
      _intro.forward();
    }
  }

  @override
  void dispose() {
    _intro.dispose();
    super.dispose();
  }

  /// A part of the intro timeline, e.g. _phase(0.35, 0.7) runs from 35% to
  /// 70% of the 1.8 seconds, with a smooth slow-down at the end.
  Animation<double> _phase(
    double begin,
    double end, [
    Curve curve = Curves.easeOutCubic,
  ]) {
    return CurvedAnimation(
      parent: _intro,
      curve: Interval(begin, end, curve: curve),
    );
  }

  void _openTeam() {
    // pushReplacement: the welcome screen is removed, so the back button
    // on the Team screen does not return here.
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: _reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 450),
        pageBuilder: (_, _, _) => widget.nextScreen,
        // Fade the Team screen in.
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    // Text on the black background is white (at least 88% opaque, so the
    // contrast stays above 4.5:1).
    final Color softWhite = Colors.white.withValues(alpha: 0.9);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.brandGradient),
        child: SafeArea(
          child: Center(
            // Scrollable, so nothing is cut off on small screens or with
            // very large text.
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildLogo(),
                    const SizedBox(height: 28),
                    _FadeSlide(
                      animation: _phase(0.35, 0.7),
                      child: Semantics(
                        header: true,
                        child: Text(
                          AppStrings.appName,
                          style: textTheme.displaySmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _FadeSlide(
                      animation: _phase(0.55, 0.9),
                      child: Text(
                        AppStrings.welcomeDescription,
                        style: textTheme.bodyLarge?.copyWith(color: softWhite),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 32),
                    _FadeSlide(
                      animation: _phase(0.7, 1.0),
                      child: FilledButton.icon(
                        onPressed: _openTeam,
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppTheme.brandDeep,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 28,
                            vertical: 16,
                          ),
                          textStyle: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        icon: const Icon(Icons.arrow_forward),
                        // Arrow after the text, like "View team ->".
                        iconAlignment: IconAlignment.end,
                        label: const Text('View team'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The logo: it fades in and grows, then the team icon appears inside it.
  Widget _buildLogo() {
    final Animation<double> appear = _phase(0.0, 0.35, Curves.easeOutBack);
    final Animation<double> showIcon = _phase(0.15, 0.6, Curves.easeOutBack);

    // FadeTransition and ScaleTransition repaint only themselves on every
    // frame, which is cheaper than rebuilding the whole screen.
    return FadeTransition(
      opacity: _phase(0.0, 0.25),
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.6, end: 1).animate(appear),
        // AnimatedBuilder rebuilds only the logo when the icon grows.
        child: AnimatedBuilder(
          animation: showIcon,
          builder: (context, _) => StaffBoardLogo(
            size: 112,
            iconProgress: showIcon.value,
            onDarkBackground: true,
          ),
        ),
      ),
    );
  }
}

/// Fades a child in while sliding it up a little.
class _FadeSlide extends StatelessWidget {
  const _FadeSlide({required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.3), // start 30% of its height lower
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    );
  }
}
