class ChallengeState {
  const ChallengeState({
    required this.hobbyId,
    required this.startedAt,
    required this.completedDays,
    this.isActive = true,
  });

  final String hobbyId;
  final DateTime startedAt;
  final Set<int> completedDays; // 1..7
  final bool isActive;

  int get nextDay {
    for (var day = 1; day <= 7; day++) {
      if (!completedDays.contains(day)) return day;
    }
    return 7;
  }

  bool get isFinished => completedDays.length >= 7;

  double get progress => completedDays.length / 7.0;

  ChallengeState copyWith({Set<int>? completedDays, bool? isActive}) => ChallengeState(
        hobbyId: hobbyId,
        startedAt: startedAt,
        completedDays: completedDays ?? this.completedDays,
        isActive: isActive ?? this.isActive,
      );

  Map<String, dynamic> toJson() => {
        'hobbyId': hobbyId,
        'startedAt': startedAt.toIso8601String(),
        'completedDays': completedDays.toList()..sort(),
        'isActive': isActive,
      };

  factory ChallengeState.fromJson(Map<String, dynamic> json) => ChallengeState(
        hobbyId: json['hobbyId'] as String,
        startedAt: DateTime.parse(json['startedAt'] as String),
        completedDays: (json['completedDays'] as List<dynamic>).map((e) => e as int).toSet(),
        isActive: json['isActive'] as bool? ?? true,
      );
}
