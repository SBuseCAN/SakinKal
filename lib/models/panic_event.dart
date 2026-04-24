class PanicEvent {
  PanicEvent({
    required this.timestampIso,
    required this.trigger,
    required this.peakMagnitude,
    this.outsideSafeZone = false,
    this.latitude,
    this.longitude,
  });

  final String timestampIso;
  final String trigger;
  final double peakMagnitude;
  final bool outsideSafeZone;
  final double? latitude;
  final double? longitude;

  factory PanicEvent.fromMap(Map<String, dynamic> map) {
    return PanicEvent(
      timestampIso: map['timestampIso'] as String,
      trigger: map['trigger'] as String,
      peakMagnitude: (map['peakMagnitude'] as num).toDouble(),
      outsideSafeZone: map['outsideSafeZone'] as bool? ?? false,
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'timestampIso': timestampIso,
      'trigger': trigger,
      'peakMagnitude': peakMagnitude,
      'outsideSafeZone': outsideSafeZone,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}