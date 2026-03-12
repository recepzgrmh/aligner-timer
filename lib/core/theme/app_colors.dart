import 'package:flutter/material.dart';

/// Material 3 Color Tokens
/// Primary: Mint/Turkuaz (Sağlık & Güven)
/// Secondary: Lavanta (Sakinlik & Destek)
class AppColors {
  // Primary - Mint/Turkuaz
  static const Color primary = Color(0xFF14B8A6);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFFE0F2F1);
  static const Color onPrimaryContainer = Color(0xFF134E4A);
  static const Color primaryFixed = Color(0xFFB2DFDB);
  static const Color primaryFixedDim = Color(0xFF80CBC4);
  static const Color onPrimaryFixed = Color(0xFF004D40);
  static const Color onPrimaryFixedVariant = Color(0xFF00695C);
  
  // Secondary - Lavanta
  static const Color secondary = Color(0xFF818CF8);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFE0E7FF);
  static const Color onSecondaryContainer = Color(0xFF3730A3);
  static const Color secondaryFixed = Color(0xFFC7D2FE);
  static const Color secondaryFixedDim = Color(0xFFA5B4FC);
  static const Color onSecondaryFixed = Color(0xFF312E81);
  static const Color onSecondaryFixedVariant = Color(0xFF4338CA);
  
  // Tertiary - Mint variant
  static const Color tertiary = Color(0xFF2DD4BF);
  static const Color onTertiary = Color(0xFF000000);
  static const Color tertiaryContainer = Color(0xFFCCFBF1);
  static const Color onTertiaryContainer = Color(0xFF115E59);
  
  // Error
  static const Color error = Color(0xFFEF4444);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFEE2E2);
  static const Color onErrorContainer = Color(0xFF991B1B);
  
  // Success
  static const Color success = Color(0xFF22C55E);
  static const Color onSuccess = Color(0xFFFFFFFF);
  static const Color successContainer = Color(0xFFDCFCE7);
  static const Color onSuccessContainer = Color(0xFF166534);
  
  // Warning
  static const Color warning = Color(0xFFF59E0B);
  static const Color onWarning = Color(0xFFFFFFFF);
  static const Color warningContainer = Color(0xFFFEF3C7);
  static const Color onWarningContainer = Color(0xFF92400E);
  
  // Surface
  static const Color surface = Color(0xFFFFFFFF);
  static const Color onSurface = Color(0xFF1E293B);
  static const Color surfaceVariant = Color(0xFFF1F5F9);
  static const Color onSurfaceVariant = Color(0xFF64748B);
  
  // Surface Containers (Material 3)
  static const Color surfaceDim = Color(0xFFD6DEE5);
  static const Color surfaceBright = Color(0xFFF8FAFC);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF8FAFC);
  static const Color surfaceContainer = Color(0xFFF1F5F9);
  static const Color surfaceContainerHigh = Color(0xFFE2E8F0);
  static const Color surfaceContainerHighest = Color(0xFFCBD5E1);
  
  // Outline
  static const Color outline = Color(0xFF94A3B8);
  static const Color outlineVariant = Color(0xFFE2E8F0);
  
  // Inverse
  static const Color inverseSurface = Color(0xFF1E293B);
  static const Color onInverseSurface = Color(0xFFF1F5F9);
  static const Color inversePrimary = Color(0xFF5EEAD4);
  
  // Scrim & Shadow
  static const Color scrim = Color(0x99000000);
  static const Color shadow = Color(0x40000000);
  
  // Accent - Pembe (Sadece özel durumlar)
  static const Color accentPink = Color(0xFFF472B6);
  static const Color onAccentPink = Color(0xFFFFFFFF);
}

/// Gradient Tanımları
class AppGradients {
  static const LinearGradient primary = LinearGradient(
    colors: [Color(0xFF14B8A6), Color(0xFF0D9488)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient success = LinearGradient(
    colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
  
  static const LinearGradient premium = LinearGradient(
    colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient subtleBackground = LinearGradient(
    colors: [Color(0xFFF8FAFC), Color(0xFFF1F5F9)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
