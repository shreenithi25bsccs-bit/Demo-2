import 'package:flutter/services.dart' show KeyDownEvent, LogicalKeyboardKey;
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../data/quiz_questions.dart';
import '../../models/quiz_profile.dart';
import '../../widgets/quiz_option_card.dart';

/// Interactive 10-question interest quiz with animated multiple-choice cards,
/// progress dots and keyboard shortcuts (1-9 to pick, Enter to continue).
class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _index = 0;
  final Map<String, Set<String>> _answers = {};

  static const List<LogicalKeyboardKey> _digitKeys = [
    LogicalKeyboardKey.digit1,
    LogicalKeyboardKey.digit2,
    LogicalKeyboardKey.digit3,
    LogicalKeyboardKey.digit4,
    LogicalKeyboardKey.digit5,
    LogicalKeyboardKey.digit6,
    LogicalKeyboardKey.digit7,
    LogicalKeyboardKey.digit8,
    LogicalKeyboardKey.digit9,
  ];

  QuizQuestion get _question => quizQuestions[_index];
  Set<String> get _selected => _answers[_question.id] ?? const <String>{};

  void _choose(String id) {
    setState(() {
      final set = {...(_answers[_question.id] ?? const <String>{})};
      if (_question.multiSelect) {
        if (!set.add(id)) set.remove(id);
      } else {
        set
          ..clear()
          ..add(id);
      }
      _answers[_question.id] = set;
    });
  }

  String _single(String questionId, String fallback) =>
      _answers[questionId]?.firstOrNull ?? fallback;

  List<String> _multi(String questionId) => _answers[questionId]?.toList() ?? const [];

  QuizProfile _buildProfile() {
    final preferred = <String>{..._multi('styles')};
    for (final id in [..._multi('vibe'), ..._multi('reward')]) {
      preferred.addAll(styleBoosts[id] ?? const <String>[]);
    }
    return QuizProfile(
      startingMood: _single('starting_mood', 'bored'),
      energy: _single('energy', 'low'),
      minutesAvailable: int.tryParse(_single('minutes', '15')) ?? 15,
      budget: _single('budget', 'under10'),
      setting: _single('setting', 'both'),
      sociality: _single('sociality', 'either'),
      preferredStyles: preferred.toList(),
      dislikes: _multi('dislikes'),
      completedAt: DateTime.now(),
    );
  }

  bool get _canContinue => _selected.isNotEmpty || _question.id == 'dislikes';

  void _next() {
    if (!_canContinue) return;
    if (_index < quizQuestions.length - 1) {
      setState(() => _index++);
    } else {
      Navigator.of(context).pop(_buildProfile());
    }
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final digitIndex = _digitKeys.indexOf(event.logicalKey);
    if (digitIndex >= 0 && digitIndex < _question.options.length) {
      _choose(_question.options[digitIndex].id);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.numpadEnter) {
      _next();
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.backspace && _index > 0) {
      setState(() => _index--);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final question = _question;
    final progress = (_index + 1) / quizQuestions.length;
    final answeredCount = _answers.values.where((s) => s.isNotEmpty).length;

    return Focus(
      autofocus: true,
      onKeyEvent: _onKey,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Question ${_index + 1} of ${quizQuestions.length}'),
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: Column(
          children: [
            Container(
              height: 10,
              color: scheme.surfaceContainer,
              child: Align(
                alignment: Alignment.centerLeft,
                child: AnimatedFractionallySizedBox(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOutCubic,
                  widthFactor: progress,
                  child: Container(color: AppTheme.coral),
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: scheme.primary,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Q ${(_index + 1).toString().padLeft(2, '0')} / ${quizQuestions.length}',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1,
                                color: scheme.onPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                            decoration: BoxDecoration(
                              color: AppTheme.coral,
                              borderRadius: BorderRadius.circular(8),
                              border: AppTheme.outlineOf(context, 1),
                            ),
                            child: Text(
                              question.multiSelect ? 'PICK ANY' : 'PICK ONE',
                              style: AppTheme.eyebrowOf(context, color: AppTheme.ink)
                                  .copyWith(fontSize: 10, letterSpacing: 0.8),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '≈ 2 MIN',
                            style: AppTheme.eyebrowOf(context).copyWith(fontSize: 10),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          for (var i = 0; i < quizQuestions.length; i++) ...[
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              margin: const EdgeInsets.only(right: 5),
                              width: i == _index ? 22 : 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: i == _index
                                    ? AppTheme.coral
                                    : i < _index || _answers[quizQuestions[i].id]?.isNotEmpty == true
                                        ? scheme.primary
                                        : scheme.outlineVariant,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ],
                          const Spacer(),
                          Text(
                            '$answeredCount / ${quizQuestions.length}',
                            style: AppTheme.eyebrowOf(context).copyWith(fontSize: 10),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 240),
                        switchInCurve: Curves.easeOutCubic,
                        transitionBuilder: (child, animation) => SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.04),
                            end: Offset.zero,
                          ).animate(animation),
                          child: FadeTransition(opacity: animation, child: child),
                        ),
                        child: Column(
                          key: ValueKey<int>(_index),
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              question.prompt,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.7,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              question.subtitle,
                              style: theme.textTheme.bodyMedium
                                  ?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                            const SizedBox(height: 24),
                            for (var i = 0; i < question.options.length; i++) ...[
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: QuizOptionCard(
                                  option: question.options[i],
                                  letter: String.fromCharCode(65 + i),
                                  selected: _selected.contains(question.options[i].id),
                                  dimmed: _selected.isNotEmpty &&
                                      !question.multiSelect &&
                                      !_selected.contains(question.options[i].id),
                                  multiSelect: question.multiSelect,
                                  onTap: () => _choose(question.options[i].id),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'TIP: PRESS 1–${question.options.length} TO PICK, ENTER TO CONTINUE',
                        style: AppTheme.eyebrowOf(context).copyWith(fontSize: 9),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: Row(
                  children: [
                    if (_index > 0) ...[
                      OutlinedButton(
                        onPressed: () => setState(() => _index--),
                        child: const Text('Back'),
                      ),
                      const SizedBox(width: 10),
                    ],
                    if (question.id == 'dislikes' && _selected.isEmpty) ...[
                      OutlinedButton(
                        onPressed: _next,
                        child: const Text('Skip'),
                      ),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _canContinue ? _next : null,
                        icon: const Icon(Icons.arrow_forward, size: 18),
                        label: Text(
                          _index == quizQuestions.length - 1 ? 'See my matches' : 'Continue',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
