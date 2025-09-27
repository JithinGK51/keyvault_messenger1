import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/app_theme.dart';
import '../models/app_settings.dart';
import 'storage_service.dart';

class ThemeService extends ChangeNotifier {
  static final ThemeService _instance = ThemeService._internal();
  factory ThemeService() => _instance;
  ThemeService._internal();

  AppTheme _currentTheme = AppThemes.themes.first;
  AppSettings _appSettings = AppSettings();

  AppTheme get currentTheme => _currentTheme;
  AppSettings get appSettings => _appSettings;

  Future<void> init() async {
    _appSettings = StorageService.getAppSettings();
    _currentTheme = _getThemeById(_appSettings.currentThemeId);
    notifyListeners();
  }

  Future<void> setTheme(String themeId) async {
    _currentTheme = _getThemeById(themeId);
    _appSettings = _appSettings.copyWith(currentThemeId: themeId);
    await StorageService.saveAppSettings(_appSettings);
    notifyListeners();
  }

  Future<void> setFontFamily(String fontFamily) async {
    _appSettings = _appSettings.copyWith(currentFontFamily: fontFamily);
    await StorageService.saveAppSettings(_appSettings);
    notifyListeners();
  }

  Future<void> setBackgroundImage(String imagePath) async {
    _appSettings = _appSettings.copyWith(backgroundImage: imagePath);
    await StorageService.saveAppSettings(_appSettings);
    notifyListeners();
  }

  Future<void> setBackgroundVideo(String videoPath) async {
    _appSettings = _appSettings.copyWith(backgroundVideo: videoPath);
    await StorageService.saveAppSettings(_appSettings);
    notifyListeners();
  }

  Future<void> setDarkMode(bool isDark) async {
    _appSettings = _appSettings.copyWith(darkMode: isDark);
    await StorageService.saveAppSettings(_appSettings);
    notifyListeners();
  }

  Future<void> setFontSize(double fontSize) async {
    _appSettings = _appSettings.copyWith(fontSize: fontSize);
    await StorageService.saveAppSettings(_appSettings);
    notifyListeners();
  }

  Future<void> setEnableAnimations(bool enable) async {
    _appSettings = _appSettings.copyWith(enableAnimations: enable);
    await StorageService.saveAppSettings(_appSettings);
    notifyListeners();
  }

  Future<void> setEnableHapticFeedback(bool enable) async {
    _appSettings = _appSettings.copyWith(enableHapticFeedback: enable);
    await StorageService.saveAppSettings(_appSettings);
    notifyListeners();
  }

  Future<void> setEnableSoundEffects(bool enable) async {
    _appSettings = _appSettings.copyWith(enableSoundEffects: enable);
    await StorageService.saveAppSettings(_appSettings);
    notifyListeners();
  }

  Future<void> setAutoSave(bool enable) async {
    _appSettings = _appSettings.copyWith(autoSave: enable);
    await StorageService.saveAppSettings(_appSettings);
    notifyListeners();
  }

  Future<void> setShowTutorial(bool show) async {
    _appSettings = _appSettings.copyWith(showTutorial: show);
    await StorageService.saveAppSettings(_appSettings);
    notifyListeners();
  }

  Future<void> setLanguage(String language) async {
    _appSettings = _appSettings.copyWith(language: language);
    await StorageService.saveAppSettings(_appSettings);
    notifyListeners();
  }

  Future<void> setEnableNotifications(bool enable) async {
    _appSettings = _appSettings.copyWith(enableNotifications: enable);
    await StorageService.saveAppSettings(_appSettings);
    notifyListeners();
  }

  Future<void> setEnableAutoBackup(bool enable) async {
    _appSettings = _appSettings.copyWith(enableAutoBackup: enable);
    await StorageService.saveAppSettings(_appSettings);
    notifyListeners();
  }

  Future<void> setBackupFrequency(int days) async {
    _appSettings = _appSettings.copyWith(backupFrequency: days);
    await StorageService.saveAppSettings(_appSettings);
    notifyListeners();
  }

  AppTheme _getThemeById(String themeId) {
    return AppThemes.themes.firstWhere(
      (theme) => theme.id == themeId,
      orElse: () => AppThemes.themes.first,
    );
  }

  ThemeData getThemeData() {
    final themeData = _currentTheme.toThemeData();

    // Apply custom font family if set
    if (_appSettings.currentFontFamily.isNotEmpty) {
      final googleFont = _getGoogleFont(_appSettings.currentFontFamily);
      return themeData.copyWith(
        textTheme: googleFont.apply(
          fontSizeFactor: _appSettings.fontSize / 16.0,
        ),
      );
    }

    return themeData.copyWith(
      textTheme: themeData.textTheme.apply(
        fontSizeFactor: _appSettings.fontSize / 16.0,
      ),
    );
  }

  TextTheme _getGoogleFont(String fontFamily) {
    switch (fontFamily) {
      case 'Roboto':
        return GoogleFonts.robotoTextTheme();
      case 'Open Sans':
        return GoogleFonts.openSansTextTheme();
      case 'Lato':
        return GoogleFonts.latoTextTheme();
      case 'Poppins':
        return GoogleFonts.poppinsTextTheme();
      case 'Montserrat':
        return GoogleFonts.montserratTextTheme();
      case 'Nunito':
        return GoogleFonts.nunitoTextTheme();
      case 'Source Sans Pro':
        return GoogleFonts.sourceSans3TextTheme();
      case 'Raleway':
        return GoogleFonts.ralewayTextTheme();
      case 'Ubuntu':
        return GoogleFonts.ubuntuTextTheme();
      case 'Oswald':
        return GoogleFonts.oswaldTextTheme();
      case 'Playfair Display':
        return GoogleFonts.playfairDisplayTextTheme();
      case 'Merriweather':
        return GoogleFonts.merriweatherTextTheme();
      case 'Crimson Text':
        return GoogleFonts.crimsonTextTextTheme();
      case 'Libre Baskerville':
        return GoogleFonts.libreBaskervilleTextTheme();
      case 'Fira Sans':
        return GoogleFonts.firaSansTextTheme();
      case 'Inter':
        return GoogleFonts.interTextTheme();
      case 'DM Sans':
        return GoogleFonts.dmSansTextTheme();
      case 'Work Sans':
        return GoogleFonts.workSansTextTheme();
      case 'Quicksand':
        return GoogleFonts.quicksandTextTheme();
      case 'Comfortaa':
        return GoogleFonts.comfortaaTextTheme();
      default:
        return GoogleFonts.robotoTextTheme();
    }
  }

  List<AppTheme> getAvailableThemes() {
    return AppThemes.themes;
  }

  List<String> getAvailableFonts() {
    return AppThemes.availableFonts;
  }

  List<Color> getAvailableColors() {
    return AppThemes.availableColors;
  }

  // Create custom theme
  Future<void> createCustomTheme({
    required String name,
    required Color primaryColor,
    required Color secondaryColor,
    required Color backgroundColor,
    required Color surfaceColor,
    required Color textColor,
    required Color accentColor,
    required bool isDark,
    required String fontFamily,
  }) async {
    final customTheme = AppTheme(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      primaryColor: primaryColor,
      secondaryColor: secondaryColor,
      backgroundColor: backgroundColor,
      surfaceColor: surfaceColor,
      textColor: textColor,
      accentColor: accentColor,
      isDark: isDark,
      fontFamily: fontFamily,
    );

    // Add to themes list
    AppThemes.themes.add(customTheme);

    // Set as current theme
    await setTheme(customTheme.id);
  }

  // Reset to default theme
  Future<void> resetToDefault() async {
    await setTheme('default');
  }

  // Get theme by name
  AppTheme? getThemeByName(String name) {
    try {
      return AppThemes.themes.firstWhere((theme) => theme.name == name);
    } catch (e) {
      return null;
    }
  }

  // Check if theme is dark
  bool get isDarkTheme => _currentTheme.isDark;

  // Get current font family
  String get currentFontFamily => _appSettings.currentFontFamily;

  // Get current font size
  double get currentFontSize => _appSettings.fontSize;

  // Get background image
  String get backgroundImage => _appSettings.backgroundImage;

  // Get background video
  String get backgroundVideo => _appSettings.backgroundVideo;

  // Check if animations are enabled
  bool get animationsEnabled => _appSettings.enableAnimations;

  // Check if haptic feedback is enabled
  bool get hapticFeedbackEnabled => _appSettings.enableHapticFeedback;

  // Check if sound effects are enabled
  bool get soundEffectsEnabled => _appSettings.enableSoundEffects;

  // Check if auto save is enabled
  bool get autoSaveEnabled => _appSettings.autoSave;

  // Check if tutorial should be shown
  bool get showTutorial => _appSettings.showTutorial;

  // Get current language
  String get currentLanguage => _appSettings.language;

  // Check if notifications are enabled
  bool get notificationsEnabled => _appSettings.enableNotifications;

  // Check if auto backup is enabled
  bool get autoBackupEnabled => _appSettings.enableAutoBackup;

  // Get backup frequency
  int get backupFrequency => _appSettings.backupFrequency;
}
