import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class GlassNavShell extends StatelessWidget {
  final Widget child;

  const GlassNavShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: AppColors.darkBgGradient,
        ),
      ),
      child: child,
    );
  }
}
