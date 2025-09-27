import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';

part 'app_settings.g.dart';

@HiveType(typeId: 2)
@JsonSerializable()
class AppSettings {
  @HiveField(0)
  final String currentThemeId;

  @HiveField(1)
  final String currentFontFamily;

  @HiveField(2)
  final String backgroundImage;

  @HiveField(3)
  final String backgroundVideo;

  @HiveField(4)
  final bool enableAnimations;

  @HiveField(5)
  final bool enableHapticFeedback;

  @HiveField(6)
  final bool enableSoundEffects;

  @HiveField(7)
  final double fontSize;

  @HiveField(8)
  final bool autoSave;

  @HiveField(9)
  final bool showTutorial;

  @HiveField(10)
  final String language;

  @HiveField(11)
  final bool darkMode;

  @HiveField(12)
  final bool enableNotifications;

  @HiveField(13)
  final bool enableAutoBackup;

  @HiveField(14)
  final int backupFrequency; // in days

  AppSettings({
    this.currentThemeId = 'default',
    this.currentFontFamily = 'Roboto',
    this.backgroundImage = '',
    this.backgroundVideo = '',
    this.enableAnimations = true,
    this.enableHapticFeedback = true,
    this.enableSoundEffects = true,
    this.fontSize = 16.0,
    this.autoSave = true,
    this.showTutorial = true,
    this.language = 'en',
    this.darkMode = false,
    this.enableNotifications = true,
    this.enableAutoBackup = false,
    this.backupFrequency = 7,
  });

  factory AppSettings.fromJson(Map<String, dynamic> json) =>
      _$AppSettingsFromJson(json);

  Map<String, dynamic> toJson() => _$AppSettingsToJson(this);

  AppSettings copyWith({
    String? currentThemeId,
    String? currentFontFamily,
    String? backgroundImage,
    String? backgroundVideo,
    bool? enableAnimations,
    bool? enableHapticFeedback,
    bool? enableSoundEffects,
    double? fontSize,
    bool? autoSave,
    bool? showTutorial,
    String? language,
    bool? darkMode,
    bool? enableNotifications,
    bool? enableAutoBackup,
    int? backupFrequency,
  }) {
    return AppSettings(
      currentThemeId: currentThemeId ?? this.currentThemeId,
      currentFontFamily: currentFontFamily ?? this.currentFontFamily,
      backgroundImage: backgroundImage ?? this.backgroundImage,
      backgroundVideo: backgroundVideo ?? this.backgroundVideo,
      enableAnimations: enableAnimations ?? this.enableAnimations,
      enableHapticFeedback: enableHapticFeedback ?? this.enableHapticFeedback,
      enableSoundEffects: enableSoundEffects ?? this.enableSoundEffects,
      fontSize: fontSize ?? this.fontSize,
      autoSave: autoSave ?? this.autoSave,
      showTutorial: showTutorial ?? this.showTutorial,
      language: language ?? this.language,
      darkMode: darkMode ?? this.darkMode,
      enableNotifications: enableNotifications ?? this.enableNotifications,
      enableAutoBackup: enableAutoBackup ?? this.enableAutoBackup,
      backupFrequency: backupFrequency ?? this.backupFrequency,
    );
  }

  @override
  String toString() {
    return 'AppSettings(currentThemeId: $currentThemeId, currentFontFamily: $currentFontFamily)';
  }
}
