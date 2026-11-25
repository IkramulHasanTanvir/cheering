import 'package:flutter/material.dart';

import 'package:cheering/core/theme/app_theme_colors.dart';

/// Figma Light Mode Palette (Exact Figma tokens)
const lightColorPalette = AppThemeColors.internal(
  // Brand
  primary: Color(0xFFE2146E),
  primaryLight: Color(0xFFFDF2F8),
  secondary: Color(0xFFEC4899),

  // Background
  background: Color(0xFFFFFFFF),
  bgSecondary: Color(0xFFF8FAFC),
  bgTertiary: Color(0xFFF1F5F9),
  bgErrorPrimary: Color(0x1ADC2626),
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
  borderPrimary: Color(0xFFCBD5E1),
  borderSecondary: Color(0xFFCBD5E1),
  borderTertiary: Color(0xFFF1F5F9),
  outline: Color(0xFFE2E8F0),

  // Text
  textPrimary: Color(0xFF0F172A),
  textSecondary: Color(0xFF475569),
  textTertiary: Color(0xFF64748B),
  textPlaceholder: Color(0xFF94A3B8),
  textAccentSolid: Color(0xFFE2146E),

  // Status
  error: Color(0xFFDC2626),
  success: Color(0xFF16A34A),
  warning: Color(0xFFF59E0B),
  info: Color(0xFF2563EB),
  blue500: Color(0xFF3B82F6),
  ratingColor: Color(0xFFFACC15),

  // Icons
  iconPrimary: Color(0xFF0F172A),
  iconSecondary: Color(0xFF475569),
  iconTertiary: Color(0xFF94A3B8),

  // Shimmer
  shimmerBase: Color(0xFFE2E8F0),
  shimmerHighlight: Color(0xFFF1F5F9),
);
