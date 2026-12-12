import 'dart:async';
import 'package:flutter/material.dart';
import '../core/app_colors.dart';

/// Smooth slide + fade page transition
Route<T> kapwaRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (_, __, ___) => page,
    transitionsBuilder: (_, animation, __, child) {
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(begin: const Offset(0.05, 0), end: Offset.zero).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// Smooth entrance animation for cards and sections
class AnimatedEntrance extends StatefulWidget {
  final Widget child;
  final int delayMs;
  const AnimatedEntrance({super.key, required this.child, this.delayMs = 0});

  @override
  State<AnimatedEntrance> createState() => _AnimatedEntranceState();
}

class _AnimatedEntranceState extends State<AnimatedEntrance> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 380));
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero).animate(_fade);
    Future.delayed(Duration(milliseconds: widget.delayMs), () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}

/// Shows an animated loading screen ONLY if a request takes > 500ms,
/// updates text if > 3s, and times out cleanly after 20s.
class KapwaLoader {
  static Future<T> run<T>(
    BuildContext context,
    Future<T> Function() task, {
    String message = 'Connecting to Kapwa...',
  }) async {
    bool dialogVisible = false;
    final statusNotifier = ValueNotifier<String>(message);

    final showTimer = Timer(const Duration(milliseconds: 500), () {
      if (!context.mounted) return;
      dialogVisible = true;
      showGeneralDialog(
        context: context,
        barrierDismissible: false,
        barrierColor: AppColors.cocoaText.withAlpha(180),
        transitionDuration: const Duration(milliseconds: 220),
        pageBuilder: (_, __, ___) => PopScope(
          canPop: false,
          child: _LoadingScreenBody(statusNotifier: statusNotifier),
        ),
      );
    });

    final slowTimer = Timer(const Duration(seconds: 3), () {
      statusNotifier.value = 'Taking a little longer than usual...\nPlease wait.';
    });

    try {
      return await task().timeout(const Duration(seconds: 20));
    } finally {
      showTimer.cancel();
      slowTimer.cancel();
      if (dialogVisible && context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }
      statusNotifier.dispose();
    }
  }
}

class _LoadingScreenBody extends StatefulWidget {
  final ValueNotifier<String> statusNotifier;
  const _LoadingScreenBody({required this.statusNotifier});

  @override
  State<_LoadingScreenBody> createState() => _LoadingScreenBodyState();
}

class _LoadingScreenBodyState extends State<_LoadingScreenBody> with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.background.withAlpha(235),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ScaleTransition(
                scale: Tween<double>(begin: 0.94, end: 1.06).animate(
                  CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
                ),
                child: Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    color: AppColors.primaryBrown,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryBrown.withAlpha(80),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    'K',
                    style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: AppColors.surface),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const SizedBox(
                width: 32,
                height: 32,
                child: CircularProgressIndicator(color: AppColors.caramel, strokeWidth: 3),
              ),
              const SizedBox(height: 18),
              ValueListenableBuilder<String>(
                valueListenable: widget.statusNotifier,
                builder: (_, text, __) => AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: Text(
                    text,
                    key: ValueKey(text),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.cocoaText,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}