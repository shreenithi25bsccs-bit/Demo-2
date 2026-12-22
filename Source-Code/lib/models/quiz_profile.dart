class QuizProfile {
  const QuizProfile({
    required this.startingMood,
    required this.energy,
    required this.minutesAvailable,
    required this.budget,
    required this.setting,
    required this.sociality,
    required this.preferredStyles,
    required this.dislikes,
    required this.completedAt,
  });

  final String startingMood; // bored | stuck | curious | burned_out
  final String energy; // low | gentle | active
  final int minutesAvailable;
  final String budget; // free | under10 | under20
  final String setting; // indoor | outdoor | both
  final String sociality; // solo | social | either
  final List<String> preferredStyles;
  final List<String> dislikes;
  final DateTime completedAt;

  Map<String, dynamic> toJson() => {
        'startingMood': startingMood,
        'energy': energy,
        'minutesAvailable': minutesAvailable,
        'budget': budget,
        'setting': setting,
        'sociality': sociality,
        'preferredStyles': preferredStyles,
        'dislikes': dislikes,
        'completedAt': completedAt.toIso8601String(),
      };

  factory QuizProfile.fromJson(Map<String, dynamic> json) => QuizProfile(
        startingMood: json['startingMood'] as String,
        energy: json['energy'] as String,
        minutesAvailable: json['minutesAvailable'] as int,
        budget: json['budget'] as String,
        setting: json['setting'] as String,
        sociality: json['sociality'] as String,
        preferredStyles: (json['preferredStyles'] as List<dynamic>).cast<String>(),
        dislikes: (json['dislikes'] as List<dynamic>).cast<String>(),
        completedAt: DateTime.parse(json['completedAt'] as String),
      );
}
