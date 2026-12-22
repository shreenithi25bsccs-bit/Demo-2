import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../data/quiz_questions.dart';
import '../../models/quiz_profile.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _index = 0;
  final Map<String, Set<String>> _answers = {};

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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final question = _question;
    final progress = (_index + 1) / quizQuestions.length;

    return Scaffold(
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
                duration: const Duration(milliseconds: 250),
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
                        Text(
                          question.multiSelect ? 'PICK ANY' : 'PICK ONE',
                          style: AppTheme.eyebrowOf(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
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
                      style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 24),
                    for (var i = 0; i < question.options.length; i++) ...[
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _OptionCard(
                          option: question.options[i],
                          letter: String.fromCharCode(65 + i),
                          selected: _selected.contains(question.options[i].id),
                          multiSelect: question.multiSelect,
                          onTap: () => _choose(question.options[i].id),
                        ),
                      ),
                    ],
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
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: FilledButton(
                      onPressed: _canContinue ? _next : null,
                      child: Text(_index == quizQuestions.length - 1 ? 'See my matches' : 'Continue'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.option,
    required this.letter,
    required this.selected,
    required this.multiSelect,
    required this.onTap,
  });

  final QuizOption option;
  final String letter;
  final bool selected;
  final bool multiSelect;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: selected ? scheme.primaryContainer : scheme.surfaceContainerLowest,
          border: AppTheme.outlineOf(context, selected ? 2 : 1.5),
          boxShadow: selected ? AppTheme.cardShadowOf(context) : null,
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: selected ? scheme.primary : scheme.surfaceContainer,
                borderRadius: BorderRadius.circular(9),
                border: AppTheme.outlineOf(context),
              ),
              alignment: Alignment.center,
              child: Text(
                letter,
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 14,
                  color: selected ? scheme.onPrimary : scheme.onSurface,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(option.emoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    option.label,
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  if (option.hint.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      option.hint,
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ],
                ],
              ),
            ),
            Icon(
              multiSelect
                  ? (selected ? Icons.check_box : Icons.check_box_outline_blank)
                  : (selected ? Icons.radio_button_checked : Icons.radio_button_unchecked),
              color: selected ? scheme.primary : scheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
