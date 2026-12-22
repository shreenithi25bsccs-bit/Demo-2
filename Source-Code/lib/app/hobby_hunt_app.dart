import 'package:material_ui/material_ui.dart';

import '../data/local_storage.dart';
import '../models/challenge_state.dart';
import '../models/mood_log.dart';
import '../models/quiz_profile.dart';
import 'navigation.dart';
import 'theme.dart';

class HobbyHuntApp extends StatefulWidget {
  const HobbyHuntApp({super.key, required this.storage});

  final LocalStorage storage;

  @override
  State<HobbyHuntApp> createState() => _HobbyHuntAppState();
}

class _HobbyHuntAppState extends State<HobbyHuntApp> {
  late QuizProfile? _profile;
  late List<ChallengeState> _challenges;
  late List<MoodLog> _logs;
  late List<String> _favorites;
  ThemeMode _themeMode = ThemeMode.system;

  @override
  void initState() {
    super.initState();
    _profile = widget.storage.loadProfile();
    _challenges = widget.storage.loadChallenges();
    _logs = widget.storage.loadLogs();
    _favorites = widget.storage.loadFavorites();
  }

  QuizProfile? get profile => _profile;
  List<ChallengeState> get challenges => _challenges;
  List<MoodLog> get logs => _logs;
  List<String> get favorites => _favorites;
  ThemeMode get themeMode => _themeMode;

  Future<void> completeQuiz(QuizProfile profile) async {
    await widget.storage.saveProfile(profile);
    if (!mounted) return;
    setState(() => _profile = profile);
  }

  Future<void> startChallenge(String hobbyId) async {
    final existing = _challenges.where((c) => c.hobbyId == hobbyId).toList();
    if (existing.isNotEmpty) return;
    final state = ChallengeState(hobbyId: hobbyId, startedAt: DateTime.now(), completedDays: const {});
    final updated = [..._challenges, state];
    await widget.storage.saveChallenges(updated);
    if (!mounted) return;
    setState(() => _challenges = updated);
  }

  Future<void> toggleChallengeDay(String hobbyId, int day) async {
    final index = _challenges.indexWhere((c) => c.hobbyId == hobbyId);
    if (index == -1) return;
    final current = _challenges[index];
    final days = {...current.completedDays};
    if (days.contains(day)) {
      days.remove(day);
    } else {
      days.add(day);
    }
    final updated = List<ChallengeState>.from(_challenges);
    updated[index] = current.copyWith(completedDays: days);
    await widget.storage.saveChallenges(updated);
    if (!mounted) return;
    setState(() => _challenges = updated);
  }

  Future<void> addLog(MoodLog log) async {
    await widget.storage.addLog(log);
    if (!mounted) return;
    setState(() => _logs = widget.storage.loadLogs());
  }

  Future<void> removeLog(String id) async {
    await widget.storage.removeLog(id);
    if (!mounted) return;
    setState(() => _logs = widget.storage.loadLogs());
  }

  Future<void> toggleFavorite(String hobbyId) async {
    final updated = _favorites.contains(hobbyId)
        ? _favorites.where((id) => id != hobbyId).toList()
        : [..._favorites, hobbyId];
    await widget.storage.saveFavorites(updated);
    if (!mounted) return;
    setState(() => _favorites = updated);
  }

  Future<void> clearAll() async {
    await widget.storage.clearAll();
    if (!mounted) return;
    setState(() {
      _profile = null;
      _challenges = const [];
      _logs = const [];
      _favorites = const [];
    });
  }

  void toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HobbyHunt',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: _themeMode,
      builder: (context, child) => HobbyHuntScope(
        profile: _profile,
        challenges: _challenges,
        logs: _logs,
        favorites: _favorites,
        themeMode: _themeMode,
        onCompleteQuiz: completeQuiz,
        onStartChallenge: startChallenge,
        onToggleChallengeDay: toggleChallengeDay,
        onAddLog: addLog,
        onRemoveLog: removeLog,
        onClearAll: clearAll,
        onToggleFavorite: toggleFavorite,
        onExportJson: widget.storage.exportJson,
        onToggleTheme: toggleTheme,
        child: child!,
      ),
      home: const AppNavigation(),
    );
  }
}
