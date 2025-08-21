import 'package:flutter/material.dart';
import 'package:bridgehear/models/sound_alert.dart';

class AlertCard extends StatefulWidget {
  final SoundAlert alert;
  final VoidCallback onAcknowledge;

  const AlertCard({
    super.key,
    required this.alert,
    required this.onAcknowledge,
  });

  @override
  State<AlertCard> createState() => _AlertCardState();
}

class _AlertCardState extends State<AlertCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(-0.3, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  IconData _getSoundIcon() {
    switch (widget.alert.soundType) {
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

  Color _getAlertColor() {
    switch (widget.alert.soundType) {
      case 'siren':
      case 'alarm':
        return Colors.red;
      case 'doorbell':
      case 'knock':
        return Colors.blue;
      case 'phone':
        return Colors.green;
      case 'baby':
        return Colors.pink;
      case 'dog':
        return Colors.brown;
      case 'bird':
        return Colors.teal;
      case 'horn':
        return Colors.orange;
      default:
        return Colors.purple;
    }
  }

  String _formatTimestamp() {
    final now = DateTime.now();
    final difference = now.difference(widget.alert.timestamp);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inDays < 1) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              child: Card(
                color: widget.alert.acknowledged
                    ? Theme.of(context).colorScheme.surfaceContainerLowest
                    : Theme.of(context).colorScheme.surface,
                child: InkWell(
                  onTap: widget.alert.acknowledged ? null : widget.onAcknowledge,
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: _getAlertColor().withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: _getAlertColor(),
                              width: 2,
                            ),
                          ),
                          child: Icon(
                            _getSoundIcon(),
                            color: _getAlertColor(),
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    widget.alert.description,
                                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      color: Theme.of(context).colorScheme.onSurface,
                                      fontWeight: FontWeight.w600,
                                      decoration: widget.alert.acknowledged
                                          ? TextDecoration.lineThrough
                                          : null,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  if (!widget.alert.acknowledged)
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: _getAlertColor(),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Text(
                                    _formatTimestamp(),
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _getAlertColor().withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      '${(widget.alert.confidence * 100).round()}% confident',
                                      style: TextStyle(
                                        color: _getAlertColor(),
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        if (widget.alert.acknowledged)
                          Icon(
                            Icons.check_circle,
                            color: Colors.green,
                          )
                        else
                          Icon(
                            Icons.touch_app,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}