import 'dart:async';

import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme.dart';
import 'login.dart';
import 'shell.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.state, this.autoAdvance = true});

  final AppState state;
  final bool autoAdvance;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.autoAdvance) {
      _timer = Timer(const Duration(milliseconds: 1900), _go);
    }
  }

  void _go() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 420),
        pageBuilder: (_, _, _) => widget.state.signedIn
            ? ShellScreen(state: widget.state)
            : LoginScreen(state: widget.state),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0.4, -0.5),
            radius: 1.2,
            colors: [Color(0xFF0E3B34), Nf.bg],
          ),
        ),
        child: Center(
          child: ScaleTransition(
            scale: CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
            child: FadeTransition(
              opacity: _controller,
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  BrandMark(size: 96),
                  SizedBox(height: 22),
                  Text(
                    'نيتروفون',
                    style: TextStyle(
                      fontFamily: Nf.font,
                      fontSize: 34,
                      fontWeight: FontWeight.w700,
                      color: Nf.text,
                      letterSpacing: 0.5,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'سرعة تستاهلها',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: Nf.font,
                      fontSize: 15,
                      color: Nf.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 56, this.radius});

  final double size;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: Nf.green,
        borderRadius: BorderRadius.circular(radius ?? size * 0.3),
        boxShadow: [
          BoxShadow(
            color: Nf.primary.withValues(alpha: 0.35),
            blurRadius: size * 0.35,
            offset: Offset(0, size * 0.1),
          ),
        ],
      ),
      child: Center(
        child: Text(
          'N',
          style: TextStyle(
            fontFamily: Nf.font,
            fontSize: size * 0.52,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF04231A),
            height: 1,
          ),
        ),
      ),
    );
  }
}
