import 'package:flutter/material.dart';

class AppGradients {
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [
      Color(0xFF0A1F44),
      Color(0xFF1E3A8A),
      Color(0xFF3B82F6),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [
      Color(0xFFF5F7FA),
      Color(0xFFE5E7EB),
    ],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
