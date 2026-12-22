import 'package:flutter_test/flutter_test.dart';
import 'package:hobby_hunt/models/quiz_profile.dart';
import 'package:hobby_hunt/services/recommendation_service.dart';

QuizProfile _profile({
  String energy = 'low',
  int minutes = 10,
  String budget = 'free',
  String setting = 'indoor',
  String sociality = 'solo',
  List<String> styles = const ['calm', 'mindful'],
  List<String> dislikes = const [],
  String mood = 'burned_out',
}) =>
    QuizProfile(
      startingMood: mood,
      energy: energy,
      minutesAvailable: minutes,
      budget: budget,
      setting: setting,
      sociality: sociality,
      preferredStyles: styles,
      dislikes: dislikes,
      completedAt: DateTime(2026),
    );

void main() {
  test('returns 12 matches sorted descending with reasons', () {
    final matches = recommend(_profile());
    expect(matches, hasLength(12));
    for (var i = 1; i < matches.length; i++) {
      expect(matches[i - 1].matchPercent, greaterThanOrEqualTo(matches[i].matchPercent));
    }
    for (final match in matches) {
      expect(match.matchPercent, greaterThanOrEqualTo(15));
      expect(match.matchPercent, lessThanOrEqualTo(99));
      expect(match.reasons, isNotEmpty);
      expect(match.reasons.length, lessThanOrEqualTo(3));
    }
  });

  test('low energy, free, indoor solo profile favours quiet zero-cost hobbies', () {
    final top = recommend(_profile()).first.hobby.id;
    expect(top, anyOf('gentle_yoga', 'origami', 'journal_collage'));
  });

  test('outdoor nature profile favours photo hunts or birdwatching', () {
    final top = recommend(
      _profile(
        energy: 'gentle',
        minutes: 20,
        setting: 'outdoor',
        styles: const ['nature', 'curious'],
        mood: 'curious',
      ),
    ).first.hobby.id;
    expect(top, anyOf('nature_photo_hunt', 'birdwatching'));
  });

  test('disliking social activities pushes game night down', () {
    final matches = recommend(_profile(dislikes: const ['social'], styles: const ['creative']));
    expect(matches.last.hobby.id, 'game_night');
  });
}
