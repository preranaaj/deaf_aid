import 'package:flutter/material.dart';
import 'package:bridgehear/services/speech_service.dart';
import 'package:bridgehear/models/conversation_message.dart';
import 'package:bridgehear/widgets/caption_text.dart';
import 'package:bridgehear/widgets/conversation_input.dart';
import 'package:bridgehear/widgets/speaker_selector.dart';

class ConversationScreen extends StatefulWidget {
  final SpeechService speechService;

  const ConversationScreen({
    super.key,
    required this.speechService,
  });

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen>
    with TickerProviderStateMixin {
  final List<ConversationMessage> _messages = [];
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _textController = TextEditingController();
  
  String _currentSpeaker = 'Speaker 1';
  bool _isSignLanguageMode = false;
  late AnimationController _micController;

  @override
  void initState() {
    super.initState();
    _micController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    widget.speechService.messageStream.listen((message) {
      setState(() {
        _messages.add(message);
      });
      _scrollToBottom();
    });
  }

  @override
  void dispose() {
    _micController.dispose();
    _scrollController.dispose();
    _textController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendTextMessage(String text) async {
    if (text.trim().isEmpty) return;

    // Add user message
    final userMessage = ConversationMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text.trim(),
      speaker: 'You',
      timestamp: DateTime.now(),
      isFromUser: true,
      type: MessageType.text,
    );

    setState(() {
      _messages.add(userMessage);
    });

    // Speak the text
    await widget.speechService.speak(text.trim());
    
    _textController.clear();
    _scrollToBottom();
  }

  void _toggleListening() async {
    if (widget.speechService.isListening) {
      await widget.speechService.stopListening();
      _micController.reverse();
    } else {
      await widget.speechService.startListening(speaker: _currentSpeaker);
      _micController.forward();
    }
    setState(() {});
  }

  void _clearConversation() {
    setState(() {
      _messages.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(
              Icons.forum,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 8),
            const Text('Conversation'),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                _isSignLanguageMode = !_isSignLanguageMode;
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    _isSignLanguageMode
                        ? 'Sign language mode enabled'
                        : 'Sign language mode disabled',
                  ),
                ),
              );
            },
            icon: Icon(
              Icons.sign_language,
              color: _isSignLanguageMode
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
          IconButton(
            onPressed: _clearConversation,
            icon: Icon(
              Icons.clear_all,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          SpeakerSelector(
            currentSpeaker: _currentSpeaker,
            onSpeakerChanged: (speaker) {
              setState(() {
                _currentSpeaker = speaker;
              });
            },
            isListening: widget.speechService.isListening,
          ),
          if (_isSignLanguageMode)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.tertiaryContainer,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Theme.of(context).colorScheme.tertiary,
                  width: 2,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.sign_language,
                    color: Theme.of(context).colorScheme.tertiary,
                    size: 48,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Sign Language Mode',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onTertiaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Camera-based gesture recognition (simulated)',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onTertiaryContainer.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: _messages.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.forum_outlined,
                          size: 64,
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Start a conversation',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Type a message or speak to begin',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4),
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final message = _messages[index];
                      return CaptionText(message: message);
                    },
                  ),
          ),
          ConversationInput(
            controller: _textController,
            onSendMessage: _sendTextMessage,
            onMicPressed: _toggleListening,
            isListening: widget.speechService.isListening,
            isSpeaking: widget.speechService.isSpeaking,
          ),
        ],
      ),
    );
  }
}