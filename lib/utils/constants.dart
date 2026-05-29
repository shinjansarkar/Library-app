import 'package:flutter/material.dart';

class AppColors {
  // Brand Colors
  static const Color primaryBlue = Color(0xFF0D62FE);
  static const Color primaryHover = Color(0xFF0B52D4);
  
  // Theme Backgrounds - Dark
  static const Color darkBg = Color(0xFF0F131A);
  static const Color darkCardBg = Color(0xFF161C24);
  static const Color darkSidebarBg = Color(0xFF1B2330);
  static const Color darkSidebarSelected = Color(0xFF2D374D);
  static const Color darkBorder = Color(0xFF263346);
  static const Color darkTextPrimary = Color(0xFFFFFFFF);
  static const Color darkTextSecondary = Color(0xFFD8E1EA);

  // Theme Backgrounds - Light
  static const Color lightBg = Color(0xFFF4F6F8);
  static const Color lightCardBg = Color(0xFFFFFFFF);
  static const Color lightSidebarBg = Color(0xFF1B2330); // Sidebar stays professional dark even in light mode (very modern)
  static const Color lightSidebarSelected = Color(0xFF2D374D);
  static const Color lightBorder = Color(0xFFE5E8EB);
  static const Color lightTextPrimary = Color(0xFF161C24);
  static const Color lightTextSecondary = Color(0xFF637381);

  // Alerts & Statuses
  static const Color successBg = Color(0xFFE3F9E5);
  static const Color successText = Color(0xFF1B872A);
  static const Color successIcon = Color(0xFF2ECC71);

  static const Color warningBg = Color(0xFFFFF7CD);
  static const Color warningText = Color(0xFFB78103);
  static const Color warningIcon = Color(0xFFF1C40F);

  static const Color errorBg = Color(0xFFFFE7D9);
  static const Color errorText = Color(0xFFB721FF); // Crimson/Violet
  static const Color errorIcon = Color(0xFFFF4842);
  static const Color criticalRed = Color(0xFFFF4842);
  static const Color criticalRedBg = Color(0xFFFFF1F0);
  static const Color criticalRedText = Color(0xFFCF1322);

  // Curated premium book cover gradients
  static const List<LinearGradient> bookGradients = [
    // 0. Midnight Blue
    LinearGradient(
      colors: [Color(0xFF1E3C72), Color(0xFF2A5298)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    // 1. Warm Sunset
    LinearGradient(
      colors: [Color(0xFFE67E22), Color(0xFFF1C40F)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    // 2. Emerald / Forest Teal
    LinearGradient(
      colors: [Color(0xFF16A085), Color(0xFF2ECC71)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    // 3. Purple Plum
    LinearGradient(
      colors: [Color(0xFF8E44AD), Color(0xFF9B59B6)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    // 4. Crimson / Slate
    LinearGradient(
      colors: [Color(0xFF2C3E50), Color(0xFFE74C3C)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    // 5. Classic Navy/Gold
    LinearGradient(
      colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    // 6. Cyberpunk Pink/Blue
    LinearGradient(
      colors: [Color(0xFF833AB4), Color(0xFFFD1D1D), Color(0xFFF5AF19)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    // 7. Rose Gold/Peach
    LinearGradient(
      colors: [Color(0xFFEC6F66), Color(0xFFF3A183)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  ];
}

class AppStyles {
  static const double sidebarWidth = 260.0;
  static const double headerHeight = 70.0;
  
  // Slightly wider sidebar and taller header to better match the provided mockups
  static const double sidebarWidthWide = 280.0;
  static const double headerHeightTall = 76.0;

  static const BorderRadius cardRadius = BorderRadius.all(Radius.circular(16.0));
  static const BorderRadius buttonRadius = BorderRadius.all(Radius.circular(8.0));
  static const BorderRadius inputRadius = BorderRadius.all(Radius.circular(10.0));

  static List<BoxShadow> cardShadow(bool isDark) {
    return [
      BoxShadow(
        color: isDark 
            ? Colors.black.withOpacity(0.3) 
            : Colors.grey.withOpacity(0.08),
        blurRadius: 16,
        offset: const Offset(0, 4),
      ),
    ];
  }
}
