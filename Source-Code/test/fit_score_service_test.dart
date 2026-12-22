import 'package:flutter_test/flutter_test.dart';
import 'package:hobby_hunt/models/challenge_state.dart';
import 'package:hobby_hunt/models/mood_log.dart';
import 'package:hobby_hunt/services/fit_score_service.dart';

MoodLog _log({
  required String id,
  required String hobbyId,
  required DateTime timestamp,
  int before = 2,
  int after = 4,
  int energy = 4,
  int enjoyment = 5,
  List<String> tags = const ['Calm'],
}) =>
    MoodLog(
      id: id,
      hobbyId: hobbyId,
      dayNumber: 1,
      timestamp: timestamp,
      moodBefore: before,
      moodAfter: after,
      energy: energy,
      enjoyment: enjoyment,
      tags: tags,
    );

void main() {
  const service = FitScoreService();

  test('challenge-only hobby is not penalized for missing mood logs', () {
    final fits = service.summarize(
      challenges: [
        ChallengeState(
          hobbyId: 'origami',
          startedAt: DateTime(2026, 12, 20),
          completedDays: {1, 2, 3},
        ),
      ],
    );
    final fit = fits['origami']!;
    expect(fit.hasData, isTrue);
    expect(fit.sessions, 0);
    expect(fit.completedDays, 3);
    expect(fit.fitScore, greaterThan(48));
    expect(service.fitAdjustment('origami', fits), greaterThanOrEqualTo(0));
  });

  test('positive mood lift and enjoyment boost fit score and adjustment', () {
    final fits = service.summarize(
      logs: [
        _log(
          id: '1',
          hobbyId: 'sketching',
          timestamp: DateTime(2026, 12, 22),
          before: 2,
          after: 5,
          energy: 4,
          enjoyment: 5,
        ),
      ],
    );
    final fit = fits['sketching']!;
    expect(fit.fitScore, greaterThan(80));
    expect(service.fitAdjustment('sketching', fits), greaterThan(0));
  });

  test('MoodStats aggregates averages and top tags descending', () {
    final stats = MoodStats.fromLogs([
      _log(
        id: '1',
        hobbyId: 'sketching',
        timestamp: DateTime(2026, 12, 21),
        before: 2,
        after: 4,
        energy: 3,
        enjoyment: 4,
        tags: const ['Calm', 'Focused'],
      ),
      _log(
        id: '2',
        hobbyId: 'origami',
        timestamp: DateTime(2026, 12, 22),
        before: 3,
        after: 5,
        energy: 5,
        enjoyment: 5,
        tags: const ['Calm', 'Playful'],
      ),
    ]);
    expect(stats.sessions, 2);
    expect(stats.avgLift, 2.0);
    expect(stats.avgEnjoyment, 4.5);
    expect(stats.topTags.first.key, 'Calm');
    expect(stats.topTags.first.value, 2);
  });

  test('last7Days maps check-ins and challenge completions to the right day', () {
    final now = DateTime(2026, 12, 22, 18);
    final days = service.last7Days(
      [
        _log(id: '1', hobbyId: 'sketching', timestamp: DateTime(2026, 12, 22, 9)),
        _log(id: '2', hobbyId: 'sketching', timestamp: DateTime(2026, 12, 20, 11)),
        // Outside 7-day window; should be ignored.
        _log(id: '3', hobbyId: 'sketching', timestamp: DateTime(2026, 12, 1, 10)),
      ],
      [
        ChallengeState(
          hobbyId: 'sketching',
          startedAt: DateTime(2026, 12, 20),
          completedDays: {1, 3},
        ),
      ],
      now: now,
    );
    expect(days, hasLength(7));
    expect(days.last.checkIns, 1);
    expect(days.last.completedDays, 1);
    expect(days[4].checkIns, 1);
    expect(days[4].completedDays, 1);
  });
}
