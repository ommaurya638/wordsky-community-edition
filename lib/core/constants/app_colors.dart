import 'package:flutter/material.dart';

/// Design tokens for WordSky Community Edition.
class AppColors {
  AppColors._();

  // Dark Theme (Deep Neutral OLED-Friendly Black & Charcoal)
  static const Color darkBackground = Color(
    0xFF09090B,
  ); // True Neutral Deep Black (Zinc 950)
  static const Color darkSurface = Color(
    0xFF121215,
  ); // Neutral Dark Charcoal (Zinc 900+)
  static const Color darkElevatedSurface = Color(
    0xFF1A1A1E,
  ); // Neutral Elevated Surface (Zinc 850)
  static const Color darkCardBorder = Color(
    0xFF26262B,
  ); // Subtle Neutral Border Divider

  // Accents (Preserved Brand Identity)
  static const Color primaryAccent = Color(
    0xFF3B82F6,
  ); // Electric Sapphire Blue
  static const Color primaryAccentHover = Color(0xFF2563EB);
  static const Color exclusiveAccent = Color(
    0xFFF59E0B,
  ); // Polished Warm Gold (Subscriber Badge)
  static const Color destructiveSafety = Color(
    0xFFEF4444,
  ); // Crimson Red (Safety, Block, Report)
  static const Color successIndicator = Color(
    0xFF10B981,
  ); // Emerald Mint (Online, Verified)
  static const Color warningIndicator = Color(0xFFF59E0B);

  // Text Colors (Neutral High-Readability Dark Mode)
  static const Color textPrimaryDark = Color(
    0xFFF4F4F5,
  ); // Neutral Crisp White (Zinc 100)
  static const Color textSecondaryDark = Color(
    0xFFA1A1AA,
  ); // Neutral Light Gray (Zinc 400)
  static const Color textTertiaryDark = Color(
    0xFF71717A,
  ); // Neutral Muted Gray (Zinc 500)

  // Chat Bubble Tokens (Dark Mode)
  static const Color outgoingBubble = Color(0xFF2563EB);
  static const Color incomingBubble = Color(
    0xFF18181B,
  ); // Neutral Charcoal Bubble
  static const Color bubbleTextOutgoing = Color(0xFFFFFFFF);
  static const Color bubbleTextIncoming = Color(0xFFF4F4F5);

  // Light Theme (Unchanged)
  static const Color lightBackground = Color(0xFFF8FAFC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightElevatedSurface = Color(0xFFF1F5F9);
  static const Color lightCardBorder = Color(0xFFE2E8F0);
  static const Color textPrimaryLight = Color(0xFF0F172A);
  static const Color textSecondaryLight = Color(0xFF475569);
}
