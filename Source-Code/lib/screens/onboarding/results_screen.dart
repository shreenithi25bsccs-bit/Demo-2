import 'package:material_ui/material_ui.dart';

import '../../app/navigation.dart';
import '../../app/theme.dart';
import '../../models/quiz_profile.dart';
import '../../services/recommendation_service.dart';
import '../../screens/discover/hobby_detail_screen.dart';
import '../../widgets/hobby_card.dart';
import '../../widgets/section_header.dart';

class ResultsScreen extends StatelessWidget {
  const ResultsScreen({super.key, required this.profile});

  final QuizProfile profile;

  @override
  Widget build(BuildContext context) {
    final scope = HobbyHuntScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final matches = recommend(profile, logs: scope.logs, challenges: scope.challenges).take(3).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Your hobby matches')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(16),
              border: AppTheme.outlineOf(context, 2),
              boxShadow: AppTheme.cardShadowOf(context),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('YOUR SHORTLIST', style: AppTheme.eyebrowOf(context, color: scheme.onPrimaryContainer)),
                const SizedBox(height: 8),
                Text(
                  'Three gentle places to start ✨',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.7,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Each comes with a cheap starter list and a 7-day beginner challenge. As you log how activities feel, these suggestions adapt to what suits you.',
                  style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onPrimaryContainer),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const SectionHeader(title: 'Best fits for you', subtitle: 'RANKED FOR YOUR ENERGY & BUDGET'),
          const SizedBox(height: 14),
          for (var i = 0; i < matches.length; i++) ...[
            HobbyCard(
              hobby: matches[i].hobby,
              index: i + 1,
              matchPercent: matches[i].matchPercent,
              reason: matches[i].reasons.first,
              reasons: matches[i].reasons,
              onTap: () async {
                await scope.onStartChallenge(matches[i].hobby.id);
                if (!context.mounted) return;
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => HobbyDetailScreen(hobby: matches[i].hobby)),
                );
              },
            ),
            const SizedBox(height: 14),
          ],
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.refresh),
            label: const Text('Retake the quiz'),
          ),
        ],
      ),
    );
  }
}
