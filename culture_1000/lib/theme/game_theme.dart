import 'package:flutter/material.dart';

class GameTheme {
  static const Color primaryColor = Color(0xFF8A2E2E);
  static const Color secondaryColor = Color(0xFF5C3B1E);
  static const Color accentColor = Color(0xFFD4A343);
  static const Color successColor = Color(0xFF4F6F52);
  static const Color errorColor = Color(0xFF9E2A2B);
  static const Color warningColor = Color(0xFFB87333);

  static const Color backgroundColor = Color(0xFF1F1A16);
  static const Color surfaceColor = Color(0xFF2E241D);
  static const Color cardColor = Color(0xFF3B2F26);

  static const Color textPrimary = Color(0xFFF7EFD8);
  static const Color textSecondary = Color(0xFFE3D2AE);
  static const Color textAccent = Color(0xFFD4A343);

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF8A2E2E), Color(0xFF5C3B1E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient accentGradient = LinearGradient(
    colors: [Color(0xFFD4A343), Color(0xFFB87333)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient successGradient = LinearGradient(
    colors: [Color(0xFF4F6F52), Color(0xFF3A5A40)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient errorGradient = LinearGradient(
    colors: [Color(0xFF9E2A2B), Color(0xFFC44536)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF3B2F26), Color(0xFF2E241D)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const double borderRadiusSmall = 8.0;
  static const double borderRadiusMedium = 16.0;
  static const double borderRadiusLarge = 24.0;

  static const double spacingXXS = 4.0;
  static const double spacingXS = 8.0;
  static const double spacingSM = 12.0;
  static const double spacingMD = 16.0;
  static const double spacingLG = 24.0;
  static const double spacingXL = 32.0;
  static const double spacingXXL = 48.0;

  static List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Colors.black.withOpacity(0.35),
      blurRadius: 20,
      offset: const Offset(0, 10),
    ),
  ];

  static List<BoxShadow> glowShadow(Color color) {
    return [
      BoxShadow(color: color.withOpacity(0.5), blurRadius: 15, spreadRadius: 2),
    ];
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: backgroundColor,
      colorScheme: const ColorScheme.dark(
        primary: primaryColor,
        secondary: secondaryColor,
        surface: surfaceColor,
        error: errorColor,
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: textPrimary,
        ),
        headlineMedium: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: textPrimary,
        ),
        headlineSmall: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        bodyLarge: TextStyle(fontSize: 16, color: textPrimary),
        bodyMedium: TextStyle(fontSize: 14, color: textSecondary),
        bodySmall: TextStyle(fontSize: 12, color: textSecondary),
      ),
    );
  }
}

class CategoryColors {
  static const Map<String, Color> colors = {
    '历史常识': Color(0xFF8A2E2E),
    '文学艺术': Color(0xFF6A4C93),
    '民俗节庆': Color(0xFFD4A343),
    '思想哲学': Color(0xFF4F6F52),
    '建筑文物': Color(0xFF7B5E57),
    '饮食文化': Color(0xFFB87333),
    '传统医学': Color(0xFF5B7C99),
    '书画艺术': Color(0xFF9C6644),
  };

  static Color getColor(String category) {
    return colors[category] ?? GameTheme.primaryColor;
  }

  static LinearGradient getGradient(String category) {
    final color = getColor(category);
    return LinearGradient(
      colors: [color, color.withOpacity(0.6)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }
}

class LevelTitles {
  static const List<String> titles = [
    '初学者',
    '书生',
    '秀才',
    '举人',
    '进士',
    '状元',
    '翰林',
    '大学士',
    '圣人',
    '仙人',
  ];

  static String getTitle(int level) {
    if (level <= 0) return titles[0];
    if (level > titles.length) return titles.last;
    return titles[level - 1];
  }
}
