import 'package:flutter/material.dart';
import 'package:bridgehear/models/user_settings.dart';
import 'package:bridgehear/services/storage_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final StorageService _storageService = StorageService.instance;
  UserSettings _settings = UserSettings();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final settings = await _storageService.loadSettings();
      setState(() {
        _settings = settings;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _saveSettings() async {
    await _storageService.saveSettings(_settings);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Settings saved!')),
      );
    }
  }

  void _updateSettings(UserSettings newSettings) {
    setState(() {
      _settings = newSettings;
    });
    _saveSettings();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(
              Icons.settings,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 8),
            const Text('Settings'),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSection(
              'Caption Settings',
              Icons.subtitles,
              [
                _buildSliderTile(
                  'Font Size',
                  _settings.captionFontSize,
                  10.0,
                  32.0,
                  (value) => _updateSettings(_settings.copyWith(captionFontSize: value)),
                  '${_settings.captionFontSize.round()}px',
                ),
                _buildSliderTile(
                  'Caption Speed',
                  _settings.captionSpeed,
                  0.5,
                  2.0,
                  (value) => _updateSettings(_settings.copyWith(captionSpeed: value)),
                  '${_settings.captionSpeed.toStringAsFixed(1)}x',
                ),
                _buildDropdownTile(
                  'Font Family',
                  _settings.captionFontFamily,
                  ['Inter', 'Roboto', 'Arial', 'Times New Roman'],
                  (value) => _updateSettings(_settings.copyWith(captionFontFamily: value)),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildSection(
              'Text-to-Speech',
              Icons.record_voice_over,
              [
                _buildSliderTile(
                  'Speaking Speed',
                  _settings.ttsSpeed,
                  0.5,
                  2.0,
                  (value) => _updateSettings(_settings.copyWith(ttsSpeed: value)),
                  '${_settings.ttsSpeed.toStringAsFixed(1)}x',
                ),
                _buildDropdownTile(
                  'Voice',
                  _settings.ttsVoice,
                  ['default', 'male', 'female'],
                  (value) => _updateSettings(_settings.copyWith(ttsVoice: value)),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildSection(
              'Alert Settings',
              Icons.notifications_active,
              [
                _buildSwitchTile(
                  'Vibration Alerts',
                  'Enable vibration for sound alerts',
                  _settings.vibrationEnabled,
                  (value) => _updateSettings(_settings.copyWith(vibrationEnabled: value)),
                ),
                _buildSwitchTile(
                  'Screen Flash',
                  'Flash screen for visual alerts',
                  _settings.flashEnabled,
                  (value) => _updateSettings(_settings.copyWith(flashEnabled: value)),
                ),
                _buildSwitchTile(
                  'Push Notifications',
                  'Show system notifications',
                  _settings.notificationsEnabled,
                  (value) => _updateSettings(_settings.copyWith(notificationsEnabled: value)),
                ),
                _buildSliderTile(
                  'Alert Sensitivity',
                  _settings.alertSensitivity,
                  0.1,
                  1.0,
                  (value) => _updateSettings(_settings.copyWith(alertSensitivity: value)),
                  '${(_settings.alertSensitivity * 100).round()}%',
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildSection(
              'Accessibility',
              Icons.accessibility,
              [
                _buildSwitchTile(
                  'Sign Language Mode',
                  'Enable camera-based gesture recognition',
                  _settings.signLanguageEnabled,
                  (value) => _updateSettings(_settings.copyWith(signLanguageEnabled: value)),
                ),
                ListTile(
                  leading: const Icon(Icons.vibration),
                  title: const Text('Vibration Patterns'),
                  subtitle: const Text('Customize vibration for different sounds'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showVibrationPatternsDialog(),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildSection(
              'About',
              Icons.info,
              [
                ListTile(
                  leading: const Icon(Icons.help),
                  title: const Text('Help & Tutorial'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showHelpDialog(),
                ),
                ListTile(
                  leading: const Icon(Icons.privacy_tip),
                  title: const Text('Privacy Policy'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showPrivacyDialog(),
                ),
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('App Version'),
                  trailing: const Text('1.0.0'),
                ),
              ],
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _showResetDialog(),
                icon: const Icon(Icons.restore),
                label: const Text('Reset to Defaults'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.errorContainer,
                  foregroundColor: Theme.of(context).colorScheme.onErrorContainer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, IconData icon, List<Widget> children) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchTile(
    String title,
    String subtitle,
    bool value,
    Function(bool) onChanged,
  ) {
    return SwitchListTile(
      title: Text(title),
      subtitle: Text(subtitle),
      value: value,
      onChanged: onChanged,
    );
  }

  Widget _buildSliderTile(
    String title,
    double value,
    double min,
    double max,
    Function(double) onChanged,
    String displayValue,
  ) {
    return ListTile(
      title: Text(title),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Slider(
            value: value,
            min: min,
            max: max,
            onChanged: onChanged,
          ),
          Text(
            displayValue,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownTile(
    String title,
    String value,
    List<String> options,
    Function(String?) onChanged,
  ) {
    return ListTile(
      title: Text(title),
      subtitle: DropdownButton<String>(
        value: value,
        isExpanded: true,
        items: options.map((option) {
          return DropdownMenuItem<String>(
            value: option,
            child: Text(option),
          );
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }

  void _showVibrationPatternsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Vibration Patterns'),
        content: const Text(
          'Customize vibration patterns for different sound types. This feature allows you to set unique vibration patterns for doorbells, alarms, phones, and other sounds.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Coming Soon'),
          ),
        ],
      ),
    );
  }

  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Help & Tutorial'),
        content: const Text(
          'BridgeHear helps deaf and hard-of-hearing users communicate effectively:\n\n'
          '• Live Captions: Real-time speech-to-text\n'
          '• Conversation: Two-way communication with TTS\n'
          '• Sound Alerts: Environmental sound detection\n'
          '• Transcripts: Meeting summaries and records\n\n'
          'Grant microphone permissions for speech recognition and speaker permissions for text-to-speech.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  void _showPrivacyDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Privacy Policy'),
        content: const Text(
          'BridgeHear respects your privacy:\n\n'
          '• Audio processing happens locally on your device\n'
          '• No speech data is sent to external servers\n'
          '• Conversation transcripts are stored locally\n'
          '• You can delete all data at any time\n\n'
          'We only use microphone access for speech recognition features.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Understand'),
          ),
        ],
      ),
    );
  }

  void _showResetDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Settings'),
        content: const Text(
          'Are you sure you want to reset all settings to their default values? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _updateSettings(UserSettings());
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Settings reset to defaults')),
              );
            },
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }
}