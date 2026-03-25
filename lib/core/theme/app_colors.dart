import 'package:flutter/material.dart';

/// Color tokens — synced with Google Stitch design tokens.
class AppColors {
  AppColors._();

  // Brand blues (from Stitch)
  static const primary = Color(0xFF1E40AF);          // blue-800
  static const primaryLight = Color(0xFF3B82F6);     // blue-500
  static const primaryDark = Color(0xFF1E3A8A);      // blue-900
  static const primaryContainer = Color(0xFFEBF5FF); // blue-50

  // Semantic
  static const secondary = Color(0xFF10B981);        // emerald-500
  static const secondaryContainer = Color(0xFFD1FAE5);
  static const error = Color(0xFFEF4444);            // red-500
  static const warning = Color(0xFFF59E0B);          // amber-500
  static const surface = Color(0xFFFFFFFF);
  static const background = Color(0xFFF8FAFC);       // slate-50
  static const onPrimary = Color(0xFFFFFFFF);
  static const onSurface = Color(0xFF1E293B);        // slate-800
  static const onSurfaceVariant = Color(0xFF64748B); // slate-500
}
