import 'package:flutter/material.dart';
import 'package:bridgehear/services/alert_service.dart';
import 'package:bridgehear/models/sound_alert.dart';
import 'package:bridgehear/widgets/alert_card.dart';
import 'package:bridgehear/widgets/sound_visualizer.dart';

class SoundAlertsScreen extends StatefulWidget {
  final AlertService alertService;

  const SoundAlertsScreen({
    super.key,
    required this.alertService,
  });

  @override
  State<SoundAlertsScreen> createState() => _SoundAlertsScreenState();
}

class _SoundAlertsScreenState extends State<SoundAlertsScreen>
    with TickerProviderStateMixin {
  late AnimationController _rippleController;
  late AnimationController _rotationController;
  
  @override
  void initState() {
    super.initState();
    _rippleController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _rotationController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );

    if (widget.alertService.isMonitoring) {
      _startAnimations();
    }

    widget.alertService.addListener(_onAlertServiceChanged);
    widget.alertService.alertStream.listen(_onNewAlert);
  }

  void _onAlertServiceChanged() {
    if (widget.alertService.isMonitoring) {
      _startAnimations();
    } else {
      _stopAnimations();
    }
  }

  void _startAnimations() {
    _rippleController.repeat();
    _rotationController.repeat();
  }

  void _stopAnimations() {
    _rippleController.stop();
    _rotationController.stop();
  }

  void _onNewAlert(SoundAlert alert) {
    // Show alert notification
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              _getSoundIcon(alert.soundType),
              color: Colors.white,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text('🔊 ${alert.description} detected!'),
            ),
          ],
        ),
        backgroundColor: Theme.of(context).colorScheme.tertiary,
        duration: const Duration(seconds: 3),
        action: SnackBarAction(
          label: 'View',
          textColor: Colors.white,
          onPressed: () {
            // Scroll to top to see latest alert
          },
        ),
      ),
    );
  }

  IconData _getSoundIcon(String soundType) {
    switch (soundType) {
      case 'doorbell':
        return Icons.doorbell;
      case 'phone':
        return Icons.phone_in_talk;
      case 'alarm':
        return Icons.alarm;
      case 'siren':
        return Icons.emergency;
      case 'horn':
        return Icons.directions_car;
      case 'knock':
        return Icons.pan_tool;
      case 'baby':
        return Icons.child_care;
      case 'dog':
        return Icons.pets;
      case 'bird':
        return Icons.flutter_dash;
      case 'music':
        return Icons.music_note;
      default:
        return Icons.volume_up;
    }
  }

  @override
  void dispose() {
    widget.alertService.removeListener(_onAlertServiceChanged);
    _rippleController.dispose();
    _rotationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(
              Icons.notifications_active,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 8),
            const Text('Sound Alerts'),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              widget.alertService.clearAllAlerts();
            },
            icon: Icon(
              Icons.clear_all,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Theme.of(context).colorScheme.primaryContainer,
                  Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.7),
                ],
              ),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
            child: Column(
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    // Ripple animations
                    if (widget.alertService.isMonitoring) ...[
                      AnimatedBuilder(
                        animation: _rippleController,
                        builder: (context, child) {
                          return Transform.scale(
                            scale: 1 + (_rippleController.value * 0.5),
                            child: Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .primary
                                      .withValues(alpha: 1 - _rippleController.value),
                                  width: 2,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      AnimatedBuilder(
                        animation: _rippleController,
                        builder: (context, child) {
                          final delayedValue = (_rippleController.value + 0.5) % 1.0;
                          return Transform.scale(
                            scale: 1 + (delayedValue * 0.5),
                            child: Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .primary
                                      .withValues(alpha: 1 - delayedValue),
                                  width: 2,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                    // Central icon
                    AnimatedBuilder(
                      animation: _rotationController,
                      builder: (context, child) {
                        return Transform.rotate(
                          angle: _rotationController.value * 2 * 3.14159,
                          child: Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: widget.alertService.isMonitoring
                                  ? Theme.of(context).colorScheme.primary
                                  : Theme.of(context).colorScheme.secondary,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .primary
                                      .withValues(alpha: 0.3),
                                  blurRadius: 20,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: Icon(
                              widget.alertService.isMonitoring
                                  ? Icons.radar
                                  : Icons.hearing,
                              color: Colors.white,
                              size: 36,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  widget.alertService.isMonitoring
                      ? 'Monitoring Environmental Sounds'
                      : 'Sound Monitoring Paused',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.alertService.isMonitoring
                      ? 'Listening for doorbells, alarms, sirens, and more...'
                      : 'Tap the button below to start monitoring',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onPrimaryContainer.withValues(alpha: 0.8),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                if (widget.alertService.isMonitoring)
                  const SoundVisualizer(),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: widget.alertService.recentAlerts.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.volume_off_outlined,
                          size: 64,
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No alerts yet',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Sound alerts will appear here when detected',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4),
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: widget.alertService.recentAlerts.length,
                    itemBuilder: (context, index) {
                      final alert = widget.alertService.recentAlerts[index];
                      return AlertCard(
                        alert: alert,
                        onAcknowledge: () {
                          widget.alertService.acknowledgeAlert(alert.id);
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          if (widget.alertService.isMonitoring) {
            await widget.alertService.stopMonitoring();
          } else {
            await widget.alertService.startMonitoring();
          }
          setState(() {});
        },
        backgroundColor: widget.alertService.isMonitoring
            ? Theme.of(context).colorScheme.error
            : Theme.of(context).colorScheme.primary,
        icon: Icon(
          widget.alertService.isMonitoring ? Icons.stop : Icons.play_arrow,
          color: Colors.white,
        ),
        label: Text(
          widget.alertService.isMonitoring ? 'Stop Monitoring' : 'Start Monitoring',
          style: const TextStyle(color: Colors.white),
        ),
      ),
    );
  }
}