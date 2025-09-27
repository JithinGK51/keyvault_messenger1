import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:flutter/material.dart';
import '../utils/color_converter.dart';

part 'app_theme.g.dart';

@HiveType(typeId: 1)
@JsonSerializable()
class AppTheme {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  @ColorConverter()
  final Color primaryColor;

  @HiveField(3)
  @ColorConverter()
  final Color secondaryColor;

  @HiveField(4)
  @ColorConverter()
  final Color backgroundColor;

  @HiveField(5)
  @ColorConverter()
  final Color surfaceColor;

  @HiveField(6)
  @ColorConverter()
  final Color textColor;

  @HiveField(7)
  @ColorConverter()
  final Color accentColor;

  @HiveField(8)
  final bool isDark;

  @HiveField(9)
  final String fontFamily;

  @HiveField(10)
  final String backgroundImage;

  @HiveField(11)
  final String backgroundVideo;

  AppTheme({
    required this.id,
    required this.name,
    required this.primaryColor,
    required this.secondaryColor,
    required this.backgroundColor,
    required this.surfaceColor,
    required this.textColor,
    required this.accentColor,
    required this.isDark,
    required this.fontFamily,
    this.backgroundImage = '',
    this.backgroundVideo = '',
  });

  factory AppTheme.fromJson(Map<String, dynamic> json) =>
      _$AppThemeFromJson(json);

  Map<String, dynamic> toJson() => _$AppThemeToJson(this);

  ThemeData toThemeData() {
    return ThemeData(
      brightness: isDark ? Brightness.dark : Brightness.light,
      primaryColor: primaryColor,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        brightness: isDark ? Brightness.dark : Brightness.light,
        primary: primaryColor,
        secondary: secondaryColor,
        surface: surfaceColor,
        onPrimary: textColor,
        onSecondary: textColor,
        onSurface: textColor,
      ),
      fontFamily: fontFamily,
      appBarTheme: AppBarTheme(
        backgroundColor: primaryColor,
        foregroundColor: textColor,
        elevation: 0,
      ),
      scaffoldBackgroundColor: backgroundColor,
      cardTheme: CardTheme(color: surfaceColor, elevation: 2),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: accentColor,
        foregroundColor: Colors.white,
      ),
    );
  }

  AppTheme copyWith({
    String? id,
    String? name,
    Color? primaryColor,
    Color? secondaryColor,
    Color? backgroundColor,
    Color? surfaceColor,
    Color? textColor,
    Color? accentColor,
    bool? isDark,
    String? fontFamily,
    String? backgroundImage,
    String? backgroundVideo,
  }) {
    return AppTheme(
      id: id ?? this.id,
      name: name ?? this.name,
      primaryColor: primaryColor ?? this.primaryColor,
      secondaryColor: secondaryColor ?? this.secondaryColor,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      surfaceColor: surfaceColor ?? this.surfaceColor,
      textColor: textColor ?? this.textColor,
      accentColor: accentColor ?? this.accentColor,
      isDark: isDark ?? this.isDark,
      fontFamily: fontFamily ?? this.fontFamily,
      backgroundImage: backgroundImage ?? this.backgroundImage,
      backgroundVideo: backgroundVideo ?? this.backgroundVideo,
    );
  }
}

// Predefined themes
class AppThemes {
  static final List<AppTheme> themes = [
    // Default Theme
    AppTheme(
      id: 'default',
      name: 'Default',
      primaryColor: const Color(0xFF075E54),
      secondaryColor: const Color(0xFF128C7E),
      backgroundColor: const Color(0xFFECE5DD),
      surfaceColor: Colors.white,
      textColor: Colors.black,
      accentColor: const Color(0xFF25D366),
      isDark: false,
      fontFamily: 'Roboto',
    ),

    // Dark Theme
    AppTheme(
      id: 'dark',
      name: 'Dark',
      primaryColor: const Color(0xFF1F1F1F),
      secondaryColor: const Color(0xFF2D2D2D),
      backgroundColor: const Color(0xFF121212),
      surfaceColor: const Color(0xFF1E1E1E),
      textColor: Colors.white,
      accentColor: const Color(0xFF00E676),
      isDark: true,
      fontFamily: 'Roboto',
    ),

    // Light Theme
    AppTheme(
      id: 'light',
      name: 'Light',
      primaryColor: const Color(0xFF1976D2),
      secondaryColor: const Color(0xFF42A5F5),
      backgroundColor: const Color(0xFFF5F5F5),
      surfaceColor: Colors.white,
      textColor: Colors.black87,
      accentColor: const Color(0xFF2196F3),
      isDark: false,
      fontFamily: 'OpenSans',
    ),

    // Kali Linux Theme
    AppTheme(
      id: 'kali',
      name: 'Kali Linux',
      primaryColor: const Color(0xFF000000),
      secondaryColor: const Color(0xFF333333),
      backgroundColor: const Color(0xFF000000),
      surfaceColor: const Color(0xFF1A1A1A),
      textColor: const Color(0xFF00FF00),
      accentColor: const Color(0xFF00FF00),
      isDark: true,
      fontFamily: 'Courier',
    ),

    // Hacker Theme
    AppTheme(
      id: 'hacker',
      name: 'Hacker',
      primaryColor: const Color(0xFF0D1117),
      secondaryColor: const Color(0xFF161B22),
      backgroundColor: const Color(0xFF0D1117),
      surfaceColor: const Color(0xFF21262D),
      textColor: const Color(0xFF00FF41),
      accentColor: const Color(0xFF00FF41),
      isDark: true,
      fontFamily: 'Monaco',
    ),
  ];

  static final List<String> availableFonts = [
    'Roboto',
    'Open Sans',
    'Lato',
    'Poppins',
    'Montserrat',
    'Nunito',
    'Source Sans Pro',
    'Raleway',
    'Ubuntu',
    'Oswald',
    'Playfair Display',
    'Merriweather',
    'Crimson Text',
    'Libre Baskerville',
    'Fira Sans',
    'Inter',
    'DM Sans',
    'Work Sans',
    'Quicksand',
    'Comfortaa',
  ];

  static final List<Color> availableColors = [
    const Color(0xFF075E54), // WhatsApp Green
    const Color(0xFF1976D2), // Blue
    const Color(0xFFE91E63), // Pink
    const Color(0xFF9C27B0), // Purple
    const Color(0xFF673AB7), // Deep Purple
    const Color(0xFF3F51B5), // Indigo
    const Color(0xFF2196F3), // Light Blue
    const Color(0xFF00BCD4), // Cyan
    const Color(0xFF009688), // Teal
    const Color(0xFF4CAF50), // Green
    const Color(0xFF8BC34A), // Light Green
    const Color(0xFFCDDC39), // Lime
    const Color(0xFFFFEB3B), // Yellow
    const Color(0xFFFFC107), // Amber
    const Color(0xFFFF9800), // Orange
    const Color(0xFFFF5722), // Deep Orange
    const Color(0xFF795548), // Brown
    const Color(0xFF607D8B), // Blue Grey
    const Color(0xFF424242), // Dark Grey
    const Color(0xFF000000), // Black
  ];
}
