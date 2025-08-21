import 'package:flutter/material.dart';
import 'package:bridgehear/services/storage_service.dart';
import 'package:bridgehear/widgets/transcript_card.dart';

class TranscriptScreen extends StatefulWidget {
  const TranscriptScreen({super.key});

  @override
  State<TranscriptScreen> createState() => _TranscriptScreenState();
}

class _TranscriptScreenState extends State<TranscriptScreen> {
  final StorageService _storageService = StorageService.instance;
  List<Map<String, dynamic>> _transcripts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTranscripts();
    _generateSampleData();
  }

  Future<void> _loadTranscripts() async {
    try {
      final transcripts = await _storageService.getAllTranscripts();
      setState(() {
        _transcripts = transcripts;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      debugPrint('Error loading transcripts: $e');
    }
  }

  Future<void> _generateSampleData() async {
    // Generate sample transcripts for demo
    final sampleTranscripts = [
      {
        'title': 'Team Meeting - March 15',
        'content': '''Sarah: Good morning everyone. Let's start with the project updates.
John: The mobile app development is on track. We've completed 70% of the features.
Sarah: That's great. Any blockers?
John: We need approval for the new API endpoints from the backend team.
Mike: I can help with that. Let me review the requirements today.
Sarah: Perfect. Lisa, how about the design review?
Lisa: All screens are approved. We're ready for implementation.
Sarah: Excellent. Let's schedule a demo for next week.''',
        'summary': 'Team discussed project progress. Mobile app 70% complete, API endpoints need backend approval, design screens approved, demo scheduled for next week.',
        'timestamp': DateTime.now().subtract(const Duration(days: 2)).toIso8601String(),
      },
      {
        'title': 'Doctor Appointment - March 12',
        'content': '''Doctor: How have you been feeling since your last visit?
Patient: Much better, thanks. The medication is helping.
Doctor: Any side effects?
Patient: Some drowsiness in the mornings, but it's manageable.
Doctor: That's normal. It should improve over time.
Patient: Should I continue with the same dosage?
Doctor: Yes, let's stick with the current plan for another month.
Patient: Okay, and about the follow-up tests?
Doctor: We'll schedule those for next month. Any other concerns?
Patient: No, I think that covers everything.''',
        'summary': 'Patient check-up went well. Medication helping with manageable side effects. Continue current dosage for another month, schedule follow-up tests.',
      },
      {
        'title': 'Client Call - March 10',
        'content': '''Client: We'd like to discuss the timeline for the project.
Developer: The current estimate is 8 weeks for completion.
Client: Can we accelerate that to 6 weeks?
Developer: That would require additional resources. Let me check with the team.
Client: What would be the cost implications?
Developer: Approximately 20% increase in budget for the additional developers.
Client: That seems reasonable. When can we get a formal proposal?
Developer: I'll have that ready by tomorrow.
Client: Perfect. Let's schedule a follow-up call for Friday.''',
        'summary': 'Client requested faster timeline (6 weeks vs 8 weeks). Requires 20% budget increase for additional resources. Formal proposal due tomorrow, follow-up Friday.',
      },
    ];

    for (int i = 0; i < sampleTranscripts.length; i++) {
      final transcript = sampleTranscripts[i];
      final id = 'sample_${DateTime.now().millisecondsSinceEpoch}_$i';
      
      await _storageService.saveTranscript(
        id,
        transcript['title']!,
        transcript['content']!,
        transcript['summary'],
      );
    }

    await _loadTranscripts();
  }

  Future<void> _deleteTranscript(String transcriptId) async {
    await _storageService.deleteTranscript(transcriptId);
    await _loadTranscripts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(
              Icons.description,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 8),
            const Text('Meeting Transcripts'),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _isLoading ? null : _loadTranscripts,
            icon: Icon(
              Icons.refresh,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _transcripts.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.description_outlined,
                        size: 64,
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No transcripts yet',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Meeting summaries and transcripts will appear here',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4),
                        ),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Icon(
                            Icons.auto_awesome,
                            color: Theme.of(context).colorScheme.tertiary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'AI-Powered Summaries',
                                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                    color: Theme.of(context).colorScheme.onSurface,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  'Long conversations automatically summarized',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _transcripts.length,
                        itemBuilder: (context, index) {
                          final transcript = _transcripts[index];
                          return TranscriptCard(
                            transcript: transcript,
                            onDelete: () => _deleteTranscript(transcript['id']),
                          );
                        },
                      ),
                    ),
                  ],
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // This would start a new recording session
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('New recording session coming soon!'),
            ),
          );
        },
        backgroundColor: Theme.of(context).colorScheme.tertiary,
        icon: const Icon(
          Icons.add,
          color: Colors.white,
        ),
        label: const Text(
          'New Recording',
          style: TextStyle(color: Colors.white),
        ),
      ),
    );
  }
}