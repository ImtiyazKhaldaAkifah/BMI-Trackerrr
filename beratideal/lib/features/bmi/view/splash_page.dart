import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../widgets/app_logo.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();

  late final Animation<double> _scale = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutBack,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _dot(bool active) => Container(
    width: 8,
    height: 8,
    margin: const EdgeInsets.symmetric(horizontal: 5),
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.white.withValues(alpha: active ? 1 : 0.4),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Stack(
        children: [
          Center(
            child: FadeTransition(
              opacity: _controller,
              child: ScaleTransition(
                scale: _scale,
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppLogo(size: 128, onDark: true),
                    SizedBox(height: 24),
                    BrandTitle(fontSize: 40, onDark: true),
                    SizedBox(height: 12),
                    Text(
                      AppTexts.tagline,
                      style: TextStyle(color: Colors.white, fontSize: 15),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Align(
            alignment: const Alignment(0, 0.85),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [_dot(true), _dot(false), _dot(false)],
            ),
          ),
        ],
      ),
    );
  }
}
