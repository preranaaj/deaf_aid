import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bridgehear/models/conversation_message.dart';
import 'package:bridgehear/models/sound_alert.dart';
import 'package:bridgehear/models/user_settings.dart';

class StorageService {
  static StorageService? _instance;
  static StorageService get instance => _instance ??= StorageService._();
  StorageService._();

  SharedPreferences? _prefs;

  Future<void> initialize() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  // User Settings
  Future<void> saveSettings(UserSettings settings) async {
    await initialize();
    await _prefs!.setString('user_settings', jsonEncode(settings.toJson()));
  }

  Future<UserSettings> loadSettings() async {
    await initialize();
    final settingsJson = _prefs!.getString('user_settings');
    if (settingsJson != null) {
      return UserSettings.fromJson(jsonDecode(settingsJson));
    }
    return UserSettings();
  }

  // Conversation History
  Future<void> saveConversation(List<ConversationMessage> messages, String sessionId) async {
    await initialize();
    final messagesJson = messages.map((msg) => msg.toJson()).toList();
    await _prefs!.setString('conversation_$sessionId', jsonEncode(messagesJson));
    
    // Keep track of conversation sessions
    final sessions = await getConversationSessions();
    if (!sessions.contains(sessionId)) {
      sessions.add(sessionId);
      await _prefs!.setStringList('conversation_sessions', sessions);
    }
  }

  Future<List<ConversationMessage>> loadConversation(String sessionId) async {
    await initialize();
    final conversationJson = _prefs!.getString('conversation_$sessionId');
    if (conversationJson != null) {
      final messagesList = jsonDecode(conversationJson) as List;
      return messagesList.map((json) => ConversationMessage.fromJson(json)).toList();
    }
    return [];
  }

  Future<List<String>> getConversationSessions() async {
    await initialize();
    return _prefs!.getStringList('conversation_sessions') ?? [];
  }

  Future<void> deleteConversation(String sessionId) async {
    await initialize();
    await _prefs!.remove('conversation_$sessionId');
    
    final sessions = await getConversationSessions();
    sessions.remove(sessionId);
    await _prefs!.setStringList('conversation_sessions', sessions);
  }

  // Sound Alerts History
  Future<void> saveAlerts(List<SoundAlert> alerts) async {
    await initialize();
    final alertsJson = alerts.map((alert) => alert.toJson()).toList();
    await _prefs!.setString('sound_alerts', jsonEncode(alertsJson));
  }

  Future<List<SoundAlert>> loadAlerts() async {
    await initialize();
    final alertsJson = _prefs!.getString('sound_alerts');
    if (alertsJson != null) {
      final alertsList = jsonDecode(alertsJson) as List;
      return alertsList.map((json) => SoundAlert.fromJson(json)).toList();
    }
    return [];
  }

  // Transcripts with summaries
  Future<void> saveTranscript(String transcriptId, String title, String content, String? summary) async {
    await initialize();
    final transcript = {
      'id': transcriptId,
      'title': title,
      'content': content,
      'summary': summary,
      'timestamp': DateTime.now().toIso8601String(),
    };
    
    await _prefs!.setString('transcript_$transcriptId', jsonEncode(transcript));
    
    final transcripts = await getTranscriptIds();
    if (!transcripts.contains(transcriptId)) {
      transcripts.add(transcriptId);
      await _prefs!.setStringList('transcript_ids', transcripts);
    }
  }

  Future<Map<String, dynamic>?> loadTranscript(String transcriptId) async {
    await initialize();
    final transcriptJson = _prefs!.getString('transcript_$transcriptId');
    if (transcriptJson != null) {
      return jsonDecode(transcriptJson);
    }
    return null;
  }

  Future<List<String>> getTranscriptIds() async {
    await initialize();
    return _prefs!.getStringList('transcript_ids') ?? [];
  }

  Future<List<Map<String, dynamic>>> getAllTranscripts() async {
    final transcriptIds = await getTranscriptIds();
    final transcripts = <Map<String, dynamic>>[];
    
    for (final id in transcriptIds) {
      final transcript = await loadTranscript(id);
      if (transcript != null) {
        transcripts.add(transcript);
      }
    }
    
    // Sort by timestamp, newest first
    transcripts.sort((a, b) => 
      DateTime.parse(b['timestamp']).compareTo(DateTime.parse(a['timestamp']))
    );
    
    return transcripts;
  }

  Future<void> deleteTranscript(String transcriptId) async {
    await initialize();
    await _prefs!.remove('transcript_$transcriptId');
    
    final transcripts = await getTranscriptIds();
    transcripts.remove(transcriptId);
    await _prefs!.setStringList('transcript_ids', transcripts);
  }

  // Clear all data
  Future<void> clearAllData() async {
    await initialize();
    await _prefs!.clear();
  }
}