import 'package:flutter/material.dart';

class UIConst {
  static const double pagePadding = 16.0;
  static const double cardRadius = 16.0;
  static const double buttonRadius = 12.0;
  static const double inputRadius = 12.0;
  static const double spacingSmall = 8.0;
  static const double spacingMedium = 16.0;
  static const double spacingLarge = 24.0;
  // Height for AppBar widgets (uses Flutter's standard toolbar height)
  static const double appBarHeight = kToolbarHeight;
  static final BoxShadow cardShadow = BoxShadow(
    blurRadius: 8,
    offset: const Offset(0, 4),
    color: Colors.black.withOpacity(0.04),
  );
}
