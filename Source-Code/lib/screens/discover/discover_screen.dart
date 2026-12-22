import 'package:material_ui/material_ui.dart';

import '../../app/navigation.dart';
import '../../app/theme.dart';
import '../../data/hobby_catalog.dart';
import '../../models/quiz_profile.dart';
import '../../screens/discover/hobby_detail_screen.dart';
import '../../screens/onboarding/quiz_screen.dart';
import '../../screens/onboarding/results_screen.dart';
import '../../widgets/hobby_card.dart';
import '../../widgets/section_header.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  String _category = 'All';

  List<String> get _categories => [
        'All',
        ...hobbyCatalog.map((h) => h.category).toSet(),
      ];

  Future<void> _openQuiz(BuildContext context, HobbyHuntScope scope) async {
    final result = await Navigator.of(context).push<QuizProfile>(
      MaterialPageRoute(builder: (_) => const QuizScreen()),
    );
    if (result != null && context.mounted) {
      await scope.onCompleteQuiz(result);
      if (!context.mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => ResultsScreen(profile: result)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scope = HobbyHuntScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final visible = _category == 'All'
        ? hobbyCatalog
        : hobbyCatalog.where((h) => h.category == _category).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'HobbyHunt',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                          letterSpacing: -1,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(color: AppTheme.coral, shape: BoxShape.circle),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'A FIELD GUIDE TO BETTER DAYS',
                    style: AppTheme.eyebrowOf(context),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Toggle light / dark theme',
              onPressed: scope.onToggleTheme,
              icon: Icon(
                scope.themeMode == ThemeMode.dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: scheme.primaryContainer,
            border: AppTheme.outlineOf(context, 2),
            boxShadow: AppTheme.cardShadowOf(context),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: scheme.onPrimaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '2-MINUTE SPARK',
                      style: AppTheme.eyebrowOf(context, color: scheme.primaryContainer),
                    ),
                  ),
                  const Spacer(),
                  Text(scope.profile == null ? '🌿' : '✨', style: const TextStyle(fontSize: 28)),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                scope.profile == null ? 'Feeling stuck or bored?' : 'Ready to try something new?',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.8,
                  color: scheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'A 2-minute quiz finds beginner-friendly hobbies that fit your energy, time, and budget — with a 7-day start and cheap supplies.',
                style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onPrimaryContainer),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: () => _openQuiz(context, scope),
                icon: const Icon(Icons.bolt_outlined),
                label: Text(scope.profile == null ? 'Take the interest quiz' : 'Retake the quiz'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 26),
        SectionHeader(
          title: 'Browse hobbies',
          subtitle: '12 FIELD NOTES · ALL EASY TO START CHEAPLY',
        ),
        const SizedBox(height: 14),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final category in _categories) ...[
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(category),
                    selected: _category == category,
                    onSelected: (_) => setState(() => _category = category),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < visible.length; i++) ...[
          HobbyCard(
            hobby: visible[i],
            index: i + 1,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => HobbyDetailScreen(hobby: visible[i])),
            ),
          ),
          const SizedBox(height: 14),
        ],
      ],
    );
  }
}
