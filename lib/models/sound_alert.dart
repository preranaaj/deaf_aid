class SoundAlert {
  final String id;
  final String soundType;
  final DateTime timestamp;
  final double confidence;
  final String description;
  final bool acknowledged;

  SoundAlert({
    required this.id,
    required this.soundType,
    required this.timestamp,
    required this.confidence,
    required this.description,
    this.acknowledged = false,
  });

  SoundAlert copyWith({
    String? id,
    String? soundType,
    DateTime? timestamp,
    double? confidence,
    String? description,
    bool? acknowledged,
  }) =>
      SoundAlert(
        id: id ?? this.id,
        soundType: soundType ?? this.soundType,
        timestamp: timestamp ?? this.timestamp,
        confidence: confidence ?? this.confidence,
        description: description ?? this.description,
        acknowledged: acknowledged ?? this.acknowledged,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'soundType': soundType,
        'timestamp': timestamp.toIso8601String(),
        'confidence': confidence,
        'description': description,
        'acknowledged': acknowledged,
      };

  factory SoundAlert.fromJson(Map<String, dynamic> json) => SoundAlert(
        id: json['id'],
        soundType: json['soundType'],
        timestamp: DateTime.parse(json['timestamp']),
        confidence: json['confidence'].toDouble(),
        description: json['description'],
        acknowledged: json['acknowledged'] ?? false,
      );
}

enum SoundType {
  doorbell,
  alarm,
  siren,
  horn,
  phone,
  knock,
  baby,
  dog,
  bird,
  music,
  other,
}