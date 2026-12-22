import '../data/hobby_catalog.dart';
import '../models/challenge_state.dart';
import '../models/hobby.dart';
import '../models/mood_log.dart';

/// Experience gathered for one hobby from local check-ins and challenge days.
class HobbyFit {
  const HobbyFit({
    required this.hobbyId,
    required this.sessions,
    required this.avgMoodLift,
    required this.avgEnjoyment,
    required this.avgEnergy,
    required this.completedDays,
    required this.challengeProgress,
    required this.isFinished,
  });

  final String hobbyId;
  final int sessions;
  final double avgMoodLift;
  final double avgEnjoyment;
  final double avgEnergy;
  final int completedDays;
  final double challengeProgress;
  final bool isFinished;

  bool get hasData => sessions > 0 || completedDays > 0;

  /// 0 when there is no local evidence yet; otherwise 0–100.
  int get fitScore {
    if (!hasData) return 0;
    final moodPart = sessions > 0
        ? avgMoodLift * 9 + (avgEnjoyment - 3) * 7 + (avgEnergy - 3) * 2
        : 0.0;
    final raw = 48 + moodPart + challengeProgress * 12;
    return raw.clamp(0, 100).round();
  }

  factory HobbyFit.fromStats({
    required String hobbyId,
    required List<MoodLog> logs,
    ChallengeState? challenge,
  }) {
    double average(List<double> values) =>
        values.isEmpty ? 0 : values.reduce((a, b) => a + b) / values.length;
    final completed = challenge?.completedDays.length ?? 0;
    return HobbyFit(
      hobbyId: hobbyId,
      sessions: logs.length,
      avgMoodLift: average(logs.map((l) => l.moodLift.toDouble()).toList()),
      avgEnjoyment: average(logs.map((l) => l.enjoyment.toDouble()).toList()),
      avgEnergy: average(logs.map((l) => l.energy.toDouble()).toList()),
      completedDays: completed,
      challengeProgress: completed / 7.0,
      isFinished: challenge?.isFinished ?? false,
    );
  }
}

/// Aggregate mood statistics across every check-in.
class MoodStats {
  const MoodStats({
    required this.sessions,
    required this.avgBefore,
    required this.avgAfter,
    required this.avgLift,
    required this.avgEnergy,
    required this.avgEnjoyment,
    required this.topTags,
  });

  final int sessions;
  final double avgBefore;
  final double avgAfter;
  final double avgLift;
  final double avgEnergy;
  final double avgEnjoyment;
  final List<MapEntry<String, int>> topTags;

  factory MoodStats.fromLogs(List<MoodLog> logs) {
    double average(List<double> values) =>
        values.isEmpty ? 0 : values.reduce((a, b) => a + b) / values.length;
    final counts = <String, int>{};
    for (final log in logs) {
      for (final tag in log.tags) {
        counts[tag] = (counts[tag] ?? 0) + 1;
      }
    }
    final topTags = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return MoodStats(
      sessions: logs.length,
      avgBefore: average(logs.map((l) => l.moodBefore.toDouble()).toList()),
      avgAfter: average(logs.map((l) => l.moodAfter.toDouble()).toList()),
      avgLift: average(logs.map((l) => l.moodLift.toDouble()).toList()),
      avgEnergy: average(logs.map((l) => l.energy.toDouble()).toList()),
      avgEnjoyment: average(logs.map((l) => l.enjoyment.toDouble()).toList()),
      topTags: topTags.take(6).toList(),
    );
  }
}

/// Check-ins and challenge completions for a single calendar day.
class DailyActivity {
  const DailyActivity({
    required this.date,
    required this.label,
    required this.checkIns,
    required this.completedDays,
  });

  final DateTime date;
  final String label;
  final int checkIns;
  final int completedDays;
  int get total => checkIns + completedDays;
  bool get isToday {
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month && date.day == now.day;
  }
}

/// Turns local mood logs and challenge progress into insights and adaptive boosts.
class FitScoreService {
  const FitScoreService();

  static const List<String> _weekdayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  Map<String, HobbyFit> summarize({
    List<MoodLog> logs = const [],
    List<ChallengeState> challenges = const [],
    List<Hobby> catalog = hobbyCatalog,
  }) {
    final byHobby = <String, List<MoodLog>>{};
    for (final log in logs) {
      byHobby.putIfAbsent(log.hobbyId, () => []).add(log);
    }
    final challengeByHobby = {
      for (final state in challenges) state.hobbyId: state,
    };
    return {
      for (final hobby in catalog)
        hobby.id: HobbyFit.fromStats(
          hobbyId: hobby.id,
          logs: byHobby[hobby.id] ?? const [],
          challenge: challengeByHobby[hobby.id],
        ),
    };
  }

  /// A small, bounded adjustment for quiz recommendations based on real sessions.
  int fitAdjustment(String hobbyId, Map<String, HobbyFit> fits) {
    final fit = fits[hobbyId];
    if (fit == null || !fit.hasData) return 0;
    final liftBonus = fit.sessions > 0
        ? (fit.avgMoodLift * 4).round().clamp(-6, 8)
        : 0;
    final joyBonus = fit.sessions > 0
        ? ((fit.avgEnjoyment - 3) * 2.5).round().clamp(-4, 6)
        : 0;
    final progressBonus = (fit.challengeProgress * 4).round();
    return (liftBonus + joyBonus + progressBonus).clamp(-10, 14);
  }

  /// Seven calendar days ending today, with check-ins and checked-off challenge days.
  List<DailyActivity> last7Days(
    List<MoodLog> logs,
    List<ChallengeState> challenges, {
    DateTime? now,
  }) {
    final today = now ?? DateTime.now();
    final start = DateTime(today.year, today.month, today.day)
        .subtract(const Duration(days: 6));
    final days = [
      for (var i = 0; i < 7; i++) start.add(Duration(days: i)),
    ];
    int indexOf(DateTime date) => days.indexWhere((d) =>
        d.year == date.year && d.month == date.month && d.day == date.day);

    final counts = List<({int checkIns, int completedDays})>.generate(
      7,
      (_) => (checkIns: 0, completedDays: 0),
    );
    for (final log in logs) {
      final i = indexOf(log.timestamp);
      if (i != -1) {
        counts[i] = (
          checkIns: counts[i].checkIns + 1,
          completedDays: counts[i].completedDays,
        );
      }
    }
    for (final state in challenges) {
      final started = DateTime(
        state.startedAt.year,
        state.startedAt.month,
        state.startedAt.day,
      );
      for (final day in state.completedDays) {
        final i = indexOf(started.add(Duration(days: day - 1)));
        if (i != -1) {
          counts[i] = (
            checkIns: counts[i].checkIns,
            completedDays: counts[i].completedDays + 1,
          );
        }
      }
    }
    return [
      for (var i = 0; i < 7; i++)
        DailyActivity(
          date: days[i],
          label: _weekdayLabels[days[i].weekday - 1],
          checkIns: counts[i].checkIns,
          completedDays: counts[i].completedDays,
        ),
    ];
  }
}
