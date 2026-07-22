import 'package:flutter/material.dart';

/// Color tokens sourced directly from DESIGN.md
/// Naming mirrors Material 3 "surface/on-surface" convention
/// so it maps 1:1 to ThemeData's ColorScheme later.
class AppColors {
  AppColors._(); // no instances — pure constants holder

  // ---- Surface (Midnight Base) ----
  static const surface = Color(0xFF0B1326);
  static const surfaceDim = Color(0xFF0B1326);
  static const surfaceBright = Color(0xFF31394D);
  static const surfaceContainerLowest = Color(0xFF060E20);
  static const surfaceContainerLow = Color(0xFF131B2E);
  static const surfaceContainer = Color(0xFF171F33);
  static const surfaceContainerHigh = Color(0xFF222A3D);
  static const surfaceContainerHighest = Color(0xFF2D3449);
  static const onSurface = Color(0xFFDAE2FD);
  static const onSurfaceVariant = Color(0xFFCFC2D6);
  static const outline = Color(0xFF988D9F);
  static const outlineVariant = Color(0xFF4D4354);

  // ---- Primary (Electric Purple) ----
  static const primary = Color(0xFFDDB7FF);
  static const onPrimary = Color(0xFF490080);
  static const primaryContainer = Color(0xFFB76DFF);
  static const onPrimaryContainer = Color(0xFF400071);
  static const inversePrimary = Color(0xFF842BD2);

  // ---- Secondary (Gold) ----
  static const secondary = Color(0xFFFFE083);
  static const onSecondary = Color(0xFF3C2F00);
  static const secondaryContainer = Color(0xFFEEC200);
  static const onSecondaryContainer = Color(0xFF645000);

  // ---- Tertiary (Emerald Green) ----
  static const tertiary = Color(0xFF4EDEA3);
  static const onTertiary = Color(0xFF003824);
  static const tertiaryContainer = Color(0xFF00A572);
  static const onTertiaryContainer = Color(0xFF00311F);

  // ---- Error ----
  static const error = Color(0xFFFFB4AB);
  static const onError = Color(0xFF690005);
  static const errorContainer = Color(0xFF93000A);
  static const onErrorContainer = Color(0xFFFFDAD6);

  // ---- Background ----
  static const background = Color(0xFF0B1326);
  static const onBackground = Color(0xFFDAE2FD);
}