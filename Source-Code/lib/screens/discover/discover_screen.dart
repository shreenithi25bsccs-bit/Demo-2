import 'package:material_ui/material_ui.dart';

import '../../app/navigation.dart';
import '../../data/hobby_catalog.dart';
import '../../models/quiz_profile.dart';
import '../../screens/discover/hobby_detail_screen.dart';
import '../../screens/onboarding/quiz_screen.dart';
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
    }
  }

  @override
  Widget build(BuildContext context) {
    final scope = HobbyHuntScope.of(context);
    final theme = Theme.of(context);
    final visible = _category == 'All'
        ? hobbyCatalog
        : hobbyCatalog.where((h) => h.category == _category).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('HobbyHunt', style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 2),
                  Text(
                    'Small steps toward something you enjoy.',
                    style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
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
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            color: theme.colorScheme.primaryContainer,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(scope.profile == null ? '🌿' : '✨', style: const TextStyle(fontSize: 28)),
                  const SizedBox(width: 10),
                  Text(
                    scope.profile == null ? 'Feeling stuck or bored?' : 'Ready to try something new?',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'A 2-minute quiz finds beginner-friendly hobbies that fit your energy, time, and budget — with a 7-day start and cheap supplies.',
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onPrimaryContainer),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => _openQuiz(context, scope),
                icon: const Icon(Icons.auto_awesome_outlined),
                label: Text(scope.profile == null ? 'Take the interest quiz' : 'Retake the quiz'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const SectionHeader(
          title: 'Browse hobbies',
          subtitle: '12 gentle ideas, all easy to start cheaply',
        ),
        const SizedBox(height: 12),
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
        for (final hobby in visible) ...[
          HobbyCard(
            hobby: hobby,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => HobbyDetailScreen(hobby: hobby)),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}
