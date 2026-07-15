import 'package:flutter/material.dart';
import 'colors.dart';

// Font family set at theme level (GoogleFonts.plusJakartaSansTextTheme).
// Styles here don't re-declare fontFamily — they inherit via DefaultTextStyle
// so `const` constructors stay valid throughout the codebase.

class AppText {
  // ── Secondary / muted ───────────────────────────────────────────────────────

  static const TextStyle micro = TextStyle(
    fontSize: 12,
    color: Colors.white54,
    height: 1.5,
    letterSpacing: 0.2,
  );

  static const TextStyle label = TextStyle(
    fontSize: 15,
    color: Colors.white60,
    fontWeight: FontWeight.w400,
    height: 1.45,
    letterSpacing: 0.1,
  );

  // ── Primary UI text ─────────────────────────────────────────────────────────

  static const TextStyle expenseTitle = TextStyle(
    fontSize: 15,
    color: Colors.white,
    fontWeight: FontWeight.w500,
    height: 1.3,
  );

  static const TextStyle section = TextStyle(
    fontSize: 18,
    color: Colors.white,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: 0.1,
  );

  static const TextStyle nav = TextStyle(
    fontSize: 18,
    color: Colors.white,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: 0.1,
  );

  static const TextStyle title = TextStyle(
    fontSize: 20,
    color: Colors.white,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: -0.1,
  );

  static const TextStyle dialogTitle = TextStyle(
    fontSize: 18,
    color: Colors.white,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: 0.1,
  );

  // ── Financial amounts — light weight for elegance, tabular for alignment ────

  // Small tile amounts (expense rows, bank transactions)
  static const TextStyle expenseAmount = TextStyle(
    fontSize: 22,
    color: Colors.white,
    fontWeight: FontWeight.w400,
    height: 1.2,
    letterSpacing: -0.3,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  // Bank transaction amount (income/expense in transaction tiles)
  static const TextStyle bankAmount = TextStyle(
    fontSize: 18,
    color: Colors.white,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: -0.2,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  // Inline stat (spent vs income labels in budget card)
  static const TextStyle greenSmall = TextStyle(
    fontSize: 15,
    color: AppColors.green,
    fontWeight: FontWeight.w600,
    height: 1.4,
    letterSpacing: 0.1,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  // Medium display amounts (income / outflow summary)
  static const TextStyle amountMedium = TextStyle(
    fontSize: 28,
    color: Colors.white,
    fontWeight: FontWeight.w300,
    height: 1.1,
    letterSpacing: -0.5,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  // Budget display — consistent light weight with other display amounts
  static const TextStyle budget = TextStyle(
    fontSize: 30,
    color: Colors.white,
    fontWeight: FontWeight.w300,
    height: 1.1,
    letterSpacing: -0.5,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  // Dialog amount input field
  static const TextStyle dialogAmount = TextStyle(
    fontSize: 32,
    color: Colors.white,
    fontWeight: FontWeight.w300,
    height: 1.1,
    letterSpacing: -0.5,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  // Large featured amount
  static const TextStyle amountLarge = TextStyle(
    fontSize: 36,
    color: Colors.white,
    fontWeight: FontWeight.w300,
    height: 1.05,
    letterSpacing: -0.8,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  // Hero balance — commanding, light weight emphasises the number not the type
  static const TextStyle hero = TextStyle(
    fontSize: 48,
    color: Colors.white,
    fontWeight: FontWeight.w300,
    height: 1.05,
    letterSpacing: -1.0,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  // ── Onboarding ──────────────────────────────────────────────────────────────

  static const TextStyle onboardingBody = TextStyle(
    fontSize: 17,
    color: Colors.white60,
    fontWeight: FontWeight.w400,
    height: 1.6,
  );

  static const TextStyle onboardingHeroSmall = TextStyle(
    fontSize: 32,
    color: Colors.white,
    fontWeight: FontWeight.w800,
    height: 1.1,
    letterSpacing: -0.3,
  );

  static const TextStyle onboardingHero = TextStyle(
    fontSize: 38,
    color: Colors.white,
    fontWeight: FontWeight.w800,
    height: 1.08,
    letterSpacing: -0.5,
  );
}
