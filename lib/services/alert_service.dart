import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:vibration/vibration.dart';
import 'package:bridgehear/models/sound_alert.dart';
import 'package:bridgehear/models/user_settings.dart';

class AlertService extends ChangeNotifier {
  final StreamController<SoundAlert> _alertController =
      StreamController<SoundAlert>.broadcast();
  
  final List<SoundAlert> _recentAlerts = [];
  bool _isMonitoring = false;
  Timer? _monitoringTimer;
  UserSettings _settings = UserSettings();

  Stream<SoundAlert> get alertStream => _alertController.stream;
  List<SoundAlert> get recentAlerts => List.unmodifiable(_recentAlerts);
  bool get isMonitoring => _isMonitoring;

  void updateSettings(UserSettings settings) {
    _settings = settings;
    notifyListeners();
  }

  Future<void> startMonitoring() async {
    if (_isMonitoring) return;
    
    _isMonitoring = true;
    notifyListeners();
    
    // Simulate sound detection with periodic checks
    _monitoringTimer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => _simulateSoundDetection(),
    );
  }

  Future<void> stopMonitoring() async {
    _isMonitoring = false;
    _monitoringTimer?.cancel();
    _monitoringTimer = null;
    notifyListeners();
  }

  void _simulateSoundDetection() {
    // Simulate random sound detection for demo purposes
    final random = Random();
    if (random.nextDouble() < 0.1) { // 10% chance every 5 seconds
      final sounds = [
        {'type': 'doorbell', 'description': 'Doorbell ringing'},
        {'type': 'phone', 'description': 'Phone ringing'},
        {'type': 'alarm', 'description': 'Alarm clock'},
        {'type': 'knock', 'description': 'Door knocking'},
        {'type': 'siren', 'description': 'Emergency siren'},
        {'type': 'horn', 'description': 'Car horn'},
        {'type': 'baby', 'description': 'Baby crying'},
        {'type': 'dog', 'description': 'Dog barking'},
        {'type': 'bird', 'description': 'Bird chirping'},
      ];
      
      final sound = sounds[random.nextInt(sounds.length)];
      final alert = SoundAlert(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        soundType: sound['type']!,
        description: sound['description']!,
        timestamp: DateTime.now(),
        confidence: 0.7 + random.nextDouble() * 0.3,
      );
      
      _processAlert(alert);
    }
  }

  void _processAlert(SoundAlert alert) {
    _recentAlerts.insert(0, alert);
    if (_recentAlerts.length > 50) {
      _recentAlerts.removeLast();
    }
    
    _alertController.add(alert);
    _triggerAlertNotifications(alert);
    notifyListeners();
  }

  Future<void> _triggerAlertNotifications(SoundAlert alert) async {
    // Vibration
    if (_settings.vibrationEnabled) {
      await _triggerVibration(alert.soundType);
    }
    
    // Flash
    if (_settings.flashEnabled) {
      await _triggerFlash();
    }
  }

  Future<void> _triggerVibration(String soundType) async {
    try {
      final hasVibrator = await Vibration.hasVibrator();
      if (hasVibrator != true) return;

      final pattern = _settings.soundVibrationPatterns[soundType];
      if (pattern != null) {
        Vibration.vibrate(pattern: pattern.pattern);
      } else {
        // Default vibration patterns for different sounds
        switch (soundType) {
          case 'doorbell':
            Vibration.vibrate(pattern: [0, 500, 200, 500]);
            break;
          case 'phone':
            Vibration.vibrate(pattern: [0, 300, 100, 300, 100, 300]);
            break;
          case 'alarm':
            Vibration.vibrate(pattern: [0, 200, 100, 200, 100, 200, 100, 200]);
            break;
          case 'siren':
            Vibration.vibrate(pattern: [0, 1000, 200, 1000]);
            break;
          default:
            Vibration.vibrate(duration: 500);
        }
      }
    } catch (e) {
      debugPrint('Vibration error: $e');
    }
  }

  Future<void> _triggerFlash() async {
    try {
      // Flash the screen by briefly changing system UI
      SystemChrome.setSystemUIOverlayStyle(
        const SystemUiOverlayStyle(
          statusBarColor: Colors.white,
          systemNavigationBarColor: Colors.white,
        ),
      );
      
      await Future.delayed(const Duration(milliseconds: 200));
      
      SystemChrome.setSystemUIOverlayStyle(
        const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: Colors.transparent,
        ),
      );
    } catch (e) {
      debugPrint('Flash error: $e');
    }
  }

  Future<void> acknowledgeAlert(String alertId) async {
    final index = _recentAlerts.indexWhere((alert) => alert.id == alertId);
    if (index != -1) {
      _recentAlerts[index] = _recentAlerts[index].copyWith(acknowledged: true);
      notifyListeners();
    }
  }

  void clearAllAlerts() {
    _recentAlerts.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    _monitoringTimer?.cancel();
    _alertController.close();
    super.dispose();
  }
}