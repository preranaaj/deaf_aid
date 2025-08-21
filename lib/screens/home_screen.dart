import 'package:flutter/material.dart';
import 'package:bridgehear/screens/live_captions_screen.dart';
import 'package:bridgehear/screens/conversation_screen.dart';
import 'package:bridgehear/screens/sound_alerts_screen.dart';
import 'package:bridgehear/screens/transcript_screen.dart';
import 'package:bridgehear/screens/settings_screen.dart';
import 'package:bridgehear/widgets/feature_card.dart';
import 'package:bridgehear/services/speech_service.dart';
import 'package:bridgehear/services/alert_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final SpeechService _speechService = SpeechService();
  final AlertService _alertService = AlertService();

  @override
  void initState() {
    super.initState();
    _initializeServices();
  }

  Future<void> _initializeServices() async {
    await _speechService.initialize();
    await _alertService.startMonitoring();
  }

  @override
  void dispose() {
    _speechService.dispose();
    _alertService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(
              Icons.hearing,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 8),
            Text(
              'BridgeHear',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
            icon: Icon(
              Icons.settings,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '👋 Welcome to BridgeHear',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Breaking down communication barriers with real-time accessibility tools',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 32),
            Text(
              'Core Features',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 1.1,
              children: [
                FeatureCard(
                  title: 'Live Captions',
                  description: 'Real-time speech to text',
                  icon: Icons.subtitles,
                  imageUrl: 'https://pixabay.com/get/gc321503e65a16489f0ca718228b7deb88adb27e88ecbacfaee1efa95d47766a25215558d62d5acfe19af23c65f9dfac273df6d261ccf4ac59749e4532d4cef29_1280.png',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => LiveCaptionsScreen(speechService: _speechService),
                      ),
                    );
                  },
                ),
                FeatureCard(
                  title: 'Conversation',
                  description: 'Two-way communication',
                  icon: Icons.forum,
                  imageUrl: 'https://pixabay.com/get/g4f78756afd7cadbe74cc597e5421bd977750435e8c642dac39fc248f6446c5c2734d48f0426638628dea655144d2102e7c11b0194e72c75240df1c20cdbab3f9_1280.jpg',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ConversationScreen(speechService: _speechService),
                      ),
                    );
                  },
                ),
                FeatureCard(
                  title: 'Sound Alerts',
                  description: 'Environmental sound detection',
                  icon: Icons.notifications_active,
                  imageUrl: 'https://pixabay.com/get/g267e9dc7035443202ef546177c79d8e6634b4240d39c2d55d0fe3fbb768217d77dfa293a9ce47f7bdba43a53c6a44a3e1f7a8024e2be359906217d67f5439100_1280.jpg',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => SoundAlertsScreen(alertService: _alertService),
                      ),
                    );
                  },
                ),
                FeatureCard(
                  title: 'Transcripts',
                  description: 'Meeting summaries',
                  icon: Icons.description,
                  imageUrl: 'https://pixabay.com/get/g087ba4b7bc3cea2b463c07e856cb079572bc61c31b39767ca2599ec9da5653eb9a58da8239fd4fd231d22b372c83e0ed85a313063459e27ae89e97a227ea9b96_1280.png',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const TranscriptScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 32),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.phone,
                          color: Theme.of(context).colorScheme.secondary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Phone Integration',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Real-time transcription during phone calls with text-to-speech capabilities.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () {
                        // Phone integration would be implemented here
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Phone integration coming soon!'),
                          ),
                        );
                      },
                      icon: Icon(
                        Icons.phone_in_talk,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      label: Text(
                        'Enable Phone Features',
                        style: TextStyle(color: Theme.of(context).colorScheme.primary),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.accessibility,
                          color: Theme.of(context).colorScheme.tertiary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Accessibility Features',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Customizable vibration patterns, screen flash alerts, and adjustable caption settings.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}