import 'package:flutter/material.dart';

/// Design tokens mapped from the Figma dark fintech UI.
abstract final class AppColors {
  static const background = Color(0xFF0B0B0B);
  static const surface = Color(0xFF161616);
  static const surfaceElevated = Color(0xFF1C1C1C);
  static const surfaceMuted = Color(0xFF222222);
  static const border = Color(0xFF2A2A2A);
  /// Profile drawer header divider (Figma).
  static const divider = Color(0xFF272729);

  static const primary = Color(0xFF1A73E8);
  static const primaryBright = Color(0xFF2D7FF9);
  /// Edit pencil on white badge (Figma profile header).
  static const editAccent = Color(0xFF8A38F5);

  static const textPrimary = Color(0xFFFFFFFF);
  static const textSecondary = Color(0xFF9E9E9E);
  static const textMuted = Color(0xFF6F6F6F);

  static const credit = Color(0xFF1A73E8);
  static const debit = Color(0xFFE53935);

  static const logoutBg = Color(0xFFFFC9C9);
  static const logoutFg = Color(0xFF8B1E1E);

  static const chipInactive = Color(0xFF1A1A1A);
  static const switchTrackOff = Color(0xFF3A3A3A);

  static const mastercardRed = Color(0xFFEB001B);
  static const mastercardOrange = Color(0xFFF79E1B);
  static const chipGold = Color(0xFFD4AF37);
}
