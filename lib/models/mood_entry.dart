class MoodEntry {
  MoodEntry({
    required this.id,
    required this.scheduledIso,
    this.score,
    this.respondedIso,
    this.missed = false,
  });

  final String id;
  final String scheduledIso;
  final int? score;
  final String? respondedIso;
  final bool missed;

  MoodEntry copyWith({
    int? score,
    String? respondedIso,
    bool? missed,
  }) {
    return MoodEntry(
      id: id,
      scheduledIso: scheduledIso,
      score: score ?? this.score,
      respondedIso: respondedIso ?? this.respondedIso,
      missed: missed ?? this.missed,
    );
  }

  factory MoodEntry.fromMap(Map<String, dynamic> map) {
    return MoodEntry(
      id: map['id'] as String,
      scheduledIso: map['scheduledIso'] as String,
      score: map['score'] as int?,
      respondedIso: map['respondedIso'] as String?,
      missed: map['missed'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'scheduledIso': scheduledIso,
      'score': score,
      'respondedIso': respondedIso,
      'missed': missed,
    };
  }
}
