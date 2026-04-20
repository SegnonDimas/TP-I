import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class ModernBackground extends StatelessWidget {
  final Widget child;

  const ModernBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    var screen = MediaQuery.of(context).size.width;
    return Stack(
      children: [
        // Base background color
        Container(color: AppColors.backgroundColor),
        
        // Circular shapes with gradients
        Positioned(
          top: -100,
          left: -50,
          child: _CircularGradient(
            size: screen>400? 600 : 300,
            colors: [
              AppColors.primaryColor.withOpacity(0.3),
              AppColors.accentColor.withOpacity(0.1),
            ],
          ),
        ),

        Positioned(
          bottom: -50,
          right: -50,
          child: _CircularGradient(
            size: screen>400? 500 : 250,
            colors: [
              AppColors.accentColor.withOpacity(0.2),
              AppColors.secondaryColor.withOpacity(0.1),
            ],
          ),
        ),
        Positioned(
          top: 200,
          right: -100,
          child: _CircularGradient(
            size: screen>400? 400 : 200,
            colors: [
              AppColors.secondaryColor.withOpacity(0.15),
              AppColors.primaryColor.withOpacity(0.05),
            ],
          ),
        ),

        Positioned(
          top: 400,
          bottom: 300,
          right: 50,
          left: 50,
          child: _CircularGradient(
            size: screen>400? 800 : 400,
            colors: [
              Colors.blue.shade800.withOpacity(0.3),
              AppColors.secondaryColor.withOpacity(0.15),
              AppColors.primaryColor.withOpacity(0.1),
            ],
          ),
        ),

        // Blur effect
        BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
          child: Container(color: Colors.transparent),
        ),
        /*Positioned(
            top: -100,
            left: -50,
            child: Image.asset(
              'assets/images/bg_decor.png',
              width: 300,
              height: 300,
              fit: BoxFit.cover,
            )
        ),*/
        
        // The actual content
        SafeArea(child: child),
      ],
    );
  }
}

class _CircularGradient extends StatelessWidget {
  final double size;
  final List<Color> colors;

  const _CircularGradient({required this.size, required this.colors});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: colors,
        ),
      ),
    );
  }
}
