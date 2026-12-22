import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/challenge_state.dart';
import '../models/mood_log.dart';
import '../models/quiz_profile.dart';

/// Offline-first local store. All HobbyHunt data stays on this device.
class LocalStorage {
  LocalStorage(this._prefs);

  final SharedPreferences _prefs;

  static const String _profileKey = 'hobbyhunt_profile';
  static const String _challengesKey = 'hobbyhunt_challenges';
  static const String _logsKey = 'hobbyhunt_logs';
  static const String _favoritesKey = 'hobbyhunt_favorites';

  static Future<LocalStorage> create() async =>
      LocalStorage(await SharedPreferences.getInstance());

  QuizProfile? loadProfile() {
    final raw = _prefs.getString(_profileKey);
    if (raw == null) return null;
    try {
      return QuizProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveProfile(QuizProfile profile) =>
      _prefs.setString(_profileKey, jsonEncode(profile.toJson()));

  Future<void> clearProfile() => _prefs.remove(_profileKey);

  List<ChallengeState> loadChallenges() {
    final raw = _prefs.getString(_challengesKey);
    if (raw == null) return const [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => ChallengeState.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveChallenges(List<ChallengeState> challenges) => _prefs.setString(
        _challengesKey,
        jsonEncode(challenges.map((c) => c.toJson()).toList()),
      );

  List<MoodLog> loadLogs() {
    final raw = _prefs.getString(_logsKey);
    if (raw == null) return const [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => MoodLog.fromJson(e as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveLogs(List<MoodLog> logs) => _prefs.setString(
        _logsKey,
        jsonEncode(logs.map((l) => l.toJson()).toList()),
      );

  Future<void> addLog(MoodLog log) async {
    final logs = [...loadLogs(), log];
    await saveLogs(logs);
  }

  Future<void> removeLog(String id) =>
      saveLogs(loadLogs().where((log) => log.id != id).toList());

  List<String> loadFavorites() {
    final raw = _prefs.getStringList(_favoritesKey);
    if (raw == null) return const [];
    return raw.toSet().toList();
  }

  Future<void> saveFavorites(List<String> hobbyIds) =>
      _prefs.setStringList(_favoritesKey, hobbyIds.toSet().toList());

  String exportJson() => jsonEncode({
        'profile': loadProfile()?.toJson(),
        'challenges': loadChallenges().map((c) => c.toJson()).toList(),
        'logs': loadLogs().map((l) => l.toJson()).toList(),
        'favorites': loadFavorites(),
      });

  Future<void> clearAll() async {
    await Future.wait([
      _prefs.remove(_profileKey),
      _prefs.remove(_challengesKey),
      _prefs.remove(_logsKey),
      _prefs.remove(_favoritesKey),
    ]);
  }
}
