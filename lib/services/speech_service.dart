import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:bridgehear/models/conversation_message.dart';

class SpeechService extends ChangeNotifier {
  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _tts = FlutterTts();
  
  bool _isListening = false;
  bool _isInitialized = false;
  bool _isSpeaking = false;
  String _currentSpeech = '';
  String _currentSpeaker = 'Unknown';
  
  final StreamController<ConversationMessage> _messageController =
      StreamController<ConversationMessage>.broadcast();
  
  bool get isListening => _isListening;
  bool get isInitialized => _isInitialized;
  bool get isSpeaking => _isSpeaking;
  String get currentSpeech => _currentSpeech;
  Stream<ConversationMessage> get messageStream => _messageController.stream;

  Future<void> initialize() async {
    try {
      _isInitialized = await _speech.initialize(
        onStatus: _onSpeechStatus,
        onError: _onSpeechError,
      );

      await _tts.setLanguage('en-US');
      await _tts.setSpeechRate(1.0);
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.0);

      _tts.setStartHandler(() {
        _isSpeaking = true;
        notifyListeners();
      });

      _tts.setCompletionHandler(() {
        _isSpeaking = false;
        notifyListeners();
      });

      notifyListeners();
    } catch (e) {
      debugPrint('Speech service initialization error: $e');
    }
  }

  Future<void> startListening({String speaker = 'Speaker'}) async {
    if (!_isInitialized) await initialize();
    
    if (_isInitialized && !_isListening) {
      _currentSpeaker = speaker;
      _currentSpeech = '';
      
      await _speech.listen(
        onResult: _onSpeechResult,
        listenFor: const Duration(minutes: 30),
        pauseFor: const Duration(seconds: 3),
        partialResults: true,
        localeId: 'en_US',
        onSoundLevelChange: _onSoundLevelChange,
      );
      
      _isListening = true;
      notifyListeners();
    }
  }

  Future<void> stopListening() async {
    if (_isListening) {
      await _speech.stop();
      _isListening = false;
      
      if (_currentSpeech.isNotEmpty) {
        _addMessage(_currentSpeech, _currentSpeaker, MessageType.speech);
        _currentSpeech = '';
      }
      
      notifyListeners();
    }
  }

  Future<void> speak(String text, {double? speed}) async {
    if (text.isEmpty) return;
    
    try {
      if (speed != null) {
        await _tts.setSpeechRate(speed);
      }
      
      await _tts.speak(text);
      
      _addMessage(text, 'You', MessageType.text);
    } catch (e) {
      debugPrint('TTS error: $e');
    }
  }

  Future<void> stopSpeaking() async {
    await _tts.stop();
    _isSpeaking = false;
    notifyListeners();
  }

  void _onSpeechResult(result) {
    _currentSpeech = result.recognizedWords;
    
    if (result.finalResult) {
      _addMessage(_currentSpeech, _currentSpeaker, MessageType.speech);
      _currentSpeech = '';
    }
    
    notifyListeners();
  }

  void _onSpeechStatus(String status) {
    if (status == 'done' || status == 'notListening') {
      _isListening = false;
      if (_currentSpeech.isNotEmpty) {
        _addMessage(_currentSpeech, _currentSpeaker, MessageType.speech);
        _currentSpeech = '';
      }
      notifyListeners();
    }
  }

  void _onSpeechError(error) {
    debugPrint('Speech recognition error: $error');
    _isListening = false;
    notifyListeners();
  }

  void _onSoundLevelChange(double level) {
    // Can be used for visual feedback
  }

  void _addMessage(String text, String speaker, MessageType type) {
    final message = ConversationMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text.trim(),
      speaker: speaker,
      timestamp: DateTime.now(),
      isFromUser: type == MessageType.text,
      type: type,
    );
    
    if (message.text.isNotEmpty) {
      _messageController.add(message);
    }
  }

  @override
  void dispose() {
    _speech.stop();
    _tts.stop();
    _messageController.close();
    super.dispose();
  }
}