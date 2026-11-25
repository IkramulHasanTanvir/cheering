import 'package:flutter/material.dart';

import 'package:cheering/core/theme/app_theme_colors.dart';

/// Dark Mode Palette (Synchronized with Figma tokens)
const darkColorPalette = AppThemeColors.internal(
  // Brand
  primary: Color(0xFFE2146E),
  primaryLight: Color(0xFF831843),
  secondary: Color(0xFFEC4899),

  // Background
  background: Color(0xFF0F172A),
  bgSecondary: Color(0xFF1E293B),
  bgTertiary: Color(0xFF334155),
  bgErrorPrimary: Color(0x1AEF4444),
  bgErrorSecondary: Color(0xFFDC2626),
  bgErrorSecondaryHover: Color(0xFFB91C1C),
  bgSuccessPrimary: Color(0x1A16A34A),
  bgSuccessSecondary: Color(0xFF16A34A),
  bgWarningSecondary: Color(0xFFEA580C),
  bgInfoPrimary: Color(0xFF2563EB),
  scheduledPrimary: Color(0xFFA855F7),
  scheduledBg: Color(0x1AA855F7),

  // Pure
  white: Color(0xFFFFFFFF),
  black: Color(0xFF000000),

  // Borders
  borderPrimary: Color(0xFF475569),
  borderSecondary: Color(0xFF475569),
  borderTertiary: Color(0xFF334155),
  outline: Color(0xFF334155),

  // Text
  textPrimary: Color(0xFFF8FAFC),
  textSecondary: Color(0xFF94A3B8),
  textTertiary: Color(0xFFCBD5E1),
  textPlaceholder: Color(0xFF64748B),
  textAccentSolid: Color(0xFFF472B6),

  // Status
  error: Color(0xFFEF4444),
  success: Color(0xFF22C55E),
  warning: Color(0xFFFBBF24),
  info: Color(0xFF3B82F6),
  blue500: Color(0xFF3B82F6),
  ratingColor: Color(0xFFFACC15),

  // Icons
  iconPrimary: Color(0xFFF8FAFC),
  iconSecondary: Color(0xFF94A3B8),
  iconTertiary: Color(0xFF64748B),

  // Shimmer
  shimmerBase: Color(0xFF1E293B),
  shimmerHighlight: Color(0xFF334155),
);
