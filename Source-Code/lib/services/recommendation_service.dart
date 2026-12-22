import '../data/hobby_catalog.dart';
import '../models/challenge_state.dart';
import '../models/hobby.dart';
import '../models/mood_log.dart';
import '../models/quiz_profile.dart';
import 'fit_score_service.dart';

class HobbyMatch {
  const HobbyMatch({
    required this.hobby,
    required this.matchPercent,
    required this.reasons,
  });

  final Hobby hobby;
  final int matchPercent;
  final List<String> reasons;

  HobbyMatch copyWith({int? matchPercent, List<String>? reasons}) => HobbyMatch(
        hobby: hobby,
        matchPercent: matchPercent ?? this.matchPercent,
        reasons: reasons ?? this.reasons,
      );
}

const Map<String, int> _budgetRank = {'free': 0, 'under10': 1, 'under20': 2};
const Map<String, int> _hobbyCostRank = {'Free': 0, 'Under \$10': 1, 'Under \$20': 2};
const Map<String, int> _energyRank = {'low': 0, 'gentle': 1, 'active': 2};

/// Scores every hobby against the quiz profile and returns them best-first.
List<HobbyMatch> recommend(
  QuizProfile profile, {
  List<Hobby> catalog = hobbyCatalog,
  List<MoodLog> logs = const [],
  List<ChallengeState> challenges = const [],
}) {
  final matches = catalog.map((hobby) => _scoreHobby(hobby, profile)).toList();
  if (logs.isNotEmpty) {
    final fits = const FitScoreService().summarize(
      logs: logs,
      challenges: challenges,
      catalog: catalog,
    );
    for (var i = 0; i < matches.length; i++) {
      final match = matches[i];
      final adjustment = const FitScoreService().fitAdjustment(match.hobby.id, fits);
      if (adjustment == 0) continue;
      final reasons = [...match.reasons];
      if (adjustment > 0 && reasons.length < 3) {
        reasons.add('You felt better after trying it');
      } else if (adjustment > 0) {
        reasons[reasons.length - 1] = 'You felt better after trying it';
      }
      matches[i] = match.copyWith(
        matchPercent: (match.matchPercent + adjustment).clamp(15, 99),
        reasons: reasons,
      );
    }
  }
  matches.sort((a, b) => b.matchPercent.compareTo(a.matchPercent));
  return matches;
}

HobbyMatch _scoreHobby(Hobby hobby, QuizProfile profile) {
  var score = 38.0;
  final reasons = <String>[];

  // Style overlap — the strongest personal signal.
  final sharedStyles = hobby.styles.where(profile.preferredStyles.contains).toList();
  if (sharedStyles.isNotEmpty) {
    score += (sharedStyles.length * 11).clamp(0, 28).toDouble();
    reasons.add('Matches your interest in ${_pretty(sharedStyles.first)}');
  }

  // Energy.
  final profileEnergy = _energyRank[profile.energy] ?? 1;
  final hobbyEnergy = _energyRank[hobby.energy] ?? 1;
  final energyGap = (profileEnergy - hobbyEnergy).abs();
  if (energyGap == 0) {
    score += 12;
    reasons.add(hobby.energy == 'low' ? 'Gentle pace, no rush' : 'Fits your energy level');
  } else if (energyGap == 1) {
    score += 4;
  } else {
    score -= 10;
  }

  // Daily time.
  if (hobby.minutesPerDay <= profile.minutesAvailable) {
    score += 12;
    reasons.add('Fits your ${profile.minutesAvailable}-minute days');
  } else {
    score -= 10 * ((hobby.minutesPerDay - profile.minutesAvailable) / 10).ceil();
  }

  // Budget.
  final budget = _budgetRank[profile.budget] ?? 1;
  final cost = _hobbyCostRank[hobby.costLevel] ?? 1;
  if (cost <= budget) {
    score += 10;
    if (cost == 0 || (budget == 1 && cost == 1)) {
      reasons.add('Cheap to start (${hobby.costLevel})');
    }
  } else {
    score -= 12 * (cost - budget);
  }

  // Setting and sociality.
  if (profile.setting == 'both' || hobby.setting == 'both' || profile.setting == hobby.setting) {
    score += 9;
  } else {
    score -= 12;
  }
  if (profile.sociality == 'either' || hobby.sociality == 'either' || profile.sociality == hobby.sociality) {
    score += 9;
    if (hobby.sociality == 'solo' && profile.sociality == 'solo') {
      reasons.add('A calm solo ritual');
    } else if (hobby.sociality == 'social' && profile.sociality == 'social') {
      reasons.add('Easy to share with others');
    }
  } else {
    score -= 10;
  }

  // Dislikes.
  final dislikes = profile.dislikes.toSet();
  if (dislikes.contains('social')) {
    if (hobby.sociality == 'social') score -= 25;
    if (hobby.sociality == 'either') score -= 6;
  }
  if (dislikes.contains('outdoor')) {
    if (hobby.setting == 'outdoor') score -= 22;
    if (hobby.setting == 'both') score -= 5;
  }
  if (dislikes.contains('spending') && cost > 0) score -= 8 * cost.toDouble();
  if (dislikes.contains('sweaty') && hobby.energy == 'active') score -= 14;
  if (dislikes.contains('mess') && {'home_baking', 'mending_thrift_flip', 'sketching'}.contains(hobby.id)) {
    score -= 8;
  }

  // Starting mood nudges.
  switch (profile.startingMood) {
    case 'burned_out':
      if (hobby.energy == 'low' && hobby.minutesPerDay <= 15) score += 10;
      break;
    case 'bored':
      if (hobby.styles.any((s) => s == 'curious' || s == 'playful')) score += 6;
      break;
    case 'stuck':
      if (hobby.styles.any((s) => s == 'creative' || s == 'building')) score += 6;
      break;
    case 'curious':
      if (hobby.styles.any((s) => s == 'curious' || s == 'nature')) score += 5;
      break;
  }

  if (reasons.length < 2) {
    reasons.add('A low-cost, beginner-friendly first week');
  }
  final percent = score.clamp(15, 99).round();
  return HobbyMatch(hobby: hobby, matchPercent: percent, reasons: reasons.take(3).toList());
}

String _pretty(String style) {
  const labels = {
    'creative': 'making things',
    'calm': 'calm activities',
    'mindful': 'mindful moments',
    'nature': 'nature',
    'physical': 'gentle movement',
    'social': 'shared play',
    'curious': 'learning new things',
    'building': 'hands-on projects',
    'playful': 'playful experiments',
  };
  return labels[style] ?? style;
}
