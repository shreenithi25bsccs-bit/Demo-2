import 'package:material_ui/material_ui.dart';

import '../models/challenge_state.dart';
import '../models/mood_log.dart';
import '../models/quiz_profile.dart';
import '../screens/challenges/challenges_screen.dart';
import '../screens/discover/discover_screen.dart';
import '../screens/insights/insights_screen.dart';
import '../screens/log/mood_log_screen.dart';

/// Provides app state and actions to every screen without external dependencies.
class HobbyHuntScope extends InheritedWidget {
  const HobbyHuntScope({
    super.key,
    required super.child,
    required this.profile,
    required this.challenges,
    required this.logs,
    required this.themeMode,
    required this.onCompleteQuiz,
    required this.onStartChallenge,
    required this.onToggleChallengeDay,
    required this.onAddLog,
    required this.onRemoveLog,
    required this.onClearAll,
    required this.onToggleTheme,
  });

  final QuizProfile? profile;
  final List<ChallengeState> challenges;
  final List<MoodLog> logs;
  final ThemeMode themeMode;
  final Future<void> Function(QuizProfile) onCompleteQuiz;
  final Future<void> Function(String hobbyId) onStartChallenge;
  final Future<void> Function(String hobbyId, int day) onToggleChallengeDay;
  final Future<void> Function(MoodLog) onAddLog;
  final Future<void> Function(String id) onRemoveLog;
  final Future<void> Function() onClearAll;
  final void Function() onToggleTheme;

  static HobbyHuntScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<HobbyHuntScope>();
    assert(scope != null, 'HobbyHuntScope not found in context');
    return scope!;
  }

  @override
  bool updateShouldNotify(HobbyHuntScope old) =>
      profile != old.profile ||
      challenges != old.challenges ||
      logs != old.logs ||
      themeMode != old.themeMode;
}

class AppNavigation extends StatefulWidget {
  const AppNavigation({
    super.key,
    required this.profile,
    required this.challenges,
    required this.logs,
    required this.themeMode,
    required this.onCompleteQuiz,
    required this.onStartChallenge,
    required this.onToggleChallengeDay,
    required this.onAddLog,
    required this.onRemoveLog,
    required this.onClearAll,
    required this.onToggleTheme,
  });

  final QuizProfile? profile;
  final List<ChallengeState> challenges;
  final List<MoodLog> logs;
  final ThemeMode themeMode;
  final Future<void> Function(QuizProfile) onCompleteQuiz;
  final Future<void> Function(String hobbyId) onStartChallenge;
  final Future<void> Function(String hobbyId, int day) onToggleChallengeDay;
  final Future<void> Function(MoodLog) onAddLog;
  final Future<void> Function(String id) onRemoveLog;
  final Future<void> Function() onClearAll;
  final void Function() onToggleTheme;

  @override
  State<AppNavigation> createState() => _AppNavigationState();
}

class _AppNavigationState extends State<AppNavigation> {
  int _index = 0;
  static const _destinations = [
    NavigationDestination(icon: Icon(Icons.explore_outlined), selectedIcon: Icon(Icons.explore), label: 'Discover'),
    NavigationDestination(icon: Icon(Icons.calendar_today_outlined), selectedIcon: Icon(Icons.calendar_today), label: 'Challenges'),
    NavigationDestination(icon: Icon(Icons.mood_outlined), selectedIcon: Icon(Icons.mood), label: 'Log'),
    NavigationDestination(icon: Icon(Icons.insights_outlined), selectedIcon: Icon(Icons.insights), label: 'Insights'),
  ];
  static const _screens = [
    DiscoverScreen(),
    ChallengesScreen(),
    MoodLogScreen(),
    InsightsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return HobbyHuntScope(
      profile: widget.profile,
      challenges: widget.challenges,
      logs: widget.logs,
      themeMode: widget.themeMode,
      onCompleteQuiz: widget.onCompleteQuiz,
      onStartChallenge: widget.onStartChallenge,
      onToggleChallengeDay: widget.onToggleChallengeDay,
      onAddLog: widget.onAddLog,
      onRemoveLog: widget.onRemoveLog,
      onClearAll: widget.onClearAll,
      onToggleTheme: widget.onToggleTheme,
      child: Scaffold(
        body: SafeArea(
          child: IndexedStack(index: _index, children: _screens),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (index) => setState(() => _index = index),
          destinations: _destinations,
        ),
      ),
    );
  }
}
