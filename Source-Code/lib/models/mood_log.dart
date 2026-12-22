class MoodLog {
  const MoodLog({
    required this.id,
    required this.hobbyId,
    required this.dayNumber,
    required this.timestamp,
    required this.moodBefore,
    required this.moodAfter,
    required this.energy,
    required this.enjoyment,
    required this.tags,
    this.note,
  });

  final String id;
  final String hobbyId;
  final int dayNumber;
  final DateTime timestamp;
  final int moodBefore; // 1..5
  final int moodAfter; // 1..5
  final int energy; // 1..5
  final int enjoyment; // 1..5
  final List<String> tags;
  final String? note;

  int get moodLift => moodAfter - moodBefore;

  Map<String, dynamic> toJson() => {
        'id': id,
        'hobbyId': hobbyId,
        'dayNumber': dayNumber,
        'timestamp': timestamp.toIso8601String(),
        'moodBefore': moodBefore,
        'moodAfter': moodAfter,
        'energy': energy,
        'enjoyment': enjoyment,
        'tags': tags,
        'note': note,
      };

  factory MoodLog.fromJson(Map<String, dynamic> json) => MoodLog(
        id: json['id'] as String,
        hobbyId: json['hobbyId'] as String,
        dayNumber: json['dayNumber'] as int,
        timestamp: DateTime.parse(json['timestamp'] as String),
        moodBefore: json['moodBefore'] as int,
        moodAfter: json['moodAfter'] as int,
        energy: json['energy'] as int,
        enjoyment: json['enjoyment'] as int,
        tags: (json['tags'] as List<dynamic>).cast<String>(),
        note: json['note'] as String?,
      );
}
