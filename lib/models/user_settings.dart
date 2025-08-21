class UserSettings {
  final double captionFontSize;
  final String captionFontFamily;
  final double captionSpeed;
  final bool vibrationEnabled;
  final bool flashEnabled;
  final bool notificationsEnabled;
  final Map<String, VibrationPattern> soundVibrationPatterns;
  final double ttsSpeed;
  final String ttsVoice;
  final bool signLanguageEnabled;
  final double alertSensitivity;

  UserSettings({
    this.captionFontSize = 16.0,
    this.captionFontFamily = 'Inter',
    this.captionSpeed = 1.0,
    this.vibrationEnabled = true,
    this.flashEnabled = true,
    this.notificationsEnabled = true,
    this.soundVibrationPatterns = const {},
    this.ttsSpeed = 1.0,
    this.ttsVoice = 'default',
    this.signLanguageEnabled = false,
    this.alertSensitivity = 0.7,
  });

  UserSettings copyWith({
    double? captionFontSize,
    String? captionFontFamily,
    double? captionSpeed,
    bool? vibrationEnabled,
    bool? flashEnabled,
    bool? notificationsEnabled,
    Map<String, VibrationPattern>? soundVibrationPatterns,
    double? ttsSpeed,
    String? ttsVoice,
    bool? signLanguageEnabled,
    double? alertSensitivity,
  }) =>
      UserSettings(
        captionFontSize: captionFontSize ?? this.captionFontSize,
        captionFontFamily: captionFontFamily ?? this.captionFontFamily,
        captionSpeed: captionSpeed ?? this.captionSpeed,
        vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
        flashEnabled: flashEnabled ?? this.flashEnabled,
        notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
        soundVibrationPatterns: soundVibrationPatterns ?? this.soundVibrationPatterns,
        ttsSpeed: ttsSpeed ?? this.ttsSpeed,
        ttsVoice: ttsVoice ?? this.ttsVoice,
        signLanguageEnabled: signLanguageEnabled ?? this.signLanguageEnabled,
        alertSensitivity: alertSensitivity ?? this.alertSensitivity,
      );

  Map<String, dynamic> toJson() => {
        'captionFontSize': captionFontSize,
        'captionFontFamily': captionFontFamily,
        'captionSpeed': captionSpeed,
        'vibrationEnabled': vibrationEnabled,
        'flashEnabled': flashEnabled,
        'notificationsEnabled': notificationsEnabled,
        'soundVibrationPatterns': soundVibrationPatterns.map(
          (key, value) => MapEntry(key, value.toJson()),
        ),
        'ttsSpeed': ttsSpeed,
        'ttsVoice': ttsVoice,
        'signLanguageEnabled': signLanguageEnabled,
        'alertSensitivity': alertSensitivity,
      };

  factory UserSettings.fromJson(Map<String, dynamic> json) {
    final patternsJson = json['soundVibrationPatterns'] as Map<String, dynamic>? ?? {};
    final patterns = patternsJson.map(
      (key, value) => MapEntry(key, VibrationPattern.fromJson(value)),
    );

    return UserSettings(
      captionFontSize: json['captionFontSize']?.toDouble() ?? 16.0,
      captionFontFamily: json['captionFontFamily'] ?? 'Inter',
      captionSpeed: json['captionSpeed']?.toDouble() ?? 1.0,
      vibrationEnabled: json['vibrationEnabled'] ?? true,
      flashEnabled: json['flashEnabled'] ?? true,
      notificationsEnabled: json['notificationsEnabled'] ?? true,
      soundVibrationPatterns: patterns,
      ttsSpeed: json['ttsSpeed']?.toDouble() ?? 1.0,
      ttsVoice: json['ttsVoice'] ?? 'default',
      signLanguageEnabled: json['signLanguageEnabled'] ?? false,
      alertSensitivity: json['alertSensitivity']?.toDouble() ?? 0.7,
    );
  }
}

class VibrationPattern {
  final List<int> pattern;
  final int intensity;

  VibrationPattern({
    required this.pattern,
    this.intensity = 100,
  });

  Map<String, dynamic> toJson() => {
        'pattern': pattern,
        'intensity': intensity,
      };

  factory VibrationPattern.fromJson(Map<String, dynamic> json) =>
      VibrationPattern(
        pattern: List<int>.from(json['pattern']),
        intensity: json['intensity'] ?? 100,
      );
}