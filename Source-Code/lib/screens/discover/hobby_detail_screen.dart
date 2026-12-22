import 'package:material_ui/material_ui.dart';

import '../../app/navigation.dart';
import '../../app/theme.dart';
import '../../models/hobby.dart';
import '../../widgets/challenge_plan_view.dart';
import '../../widgets/favorite_button.dart';
import '../../widgets/starter_list_view.dart';

class HobbyDetailScreen extends StatefulWidget {
  const HobbyDetailScreen({super.key, required this.hobby});

  final Hobby hobby;

  @override
  State<HobbyDetailScreen> createState() => _HobbyDetailScreenState();
}

class _HobbyDetailScreenState extends State<HobbyDetailScreen> {
  bool _starting = false;

  @override
  Widget build(BuildContext context) {
    final scope = HobbyHuntScope.of(context);
    final theme = Theme.of(context);
    final hobby = widget.hobby;
    final challenge = scope.challenges.where((c) => c.hobbyId == hobby.id).firstOrNull;
    final accent = Color(hobby.accentHex);

    return Scaffold(
      appBar: AppBar(
        title: Text(hobby.name),
        actions: [FavoriteButton(hobbyId: hobby.id)],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 30),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(18),
              border: AppTheme.outlineOf(context, 2),
              boxShadow: AppTheme.cardShadowOf(context),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(hobby.emoji, style: const TextStyle(fontSize: 40)),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(hobby.category.toUpperCase(), style: AppTheme.eyebrowOf(context)),
                          const SizedBox(height: 4),
                          Text(
                            hobby.name,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.6,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  hobby.tagline,
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(hobby.description, style: theme.textTheme.bodyMedium),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _MetaStamp(label: '${hobby.minutesPerDay} MIN/DAY'),
                    _MetaStamp(label: hobby.costLevel.toUpperCase()),
                    _MetaStamp(label: hobby.energy.toUpperCase()),
                  ],
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _starting
                        ? null
                        : () async {
                            setState(() => _starting = true);
                            await scope.onStartChallenge(hobby.id);
                            if (mounted) setState(() => _starting = false);
                          },
                    icon: Icon(challenge == null ? Icons.flag_outlined : Icons.check_circle_outline),
                    label: Text(challenge == null
                        ? 'Start 7-day challenge'
                        : challenge.isFinished
                            ? 'Challenge complete 🎉'
                            : 'Continue 7-day challenge'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          StarterListView(
            items: hobby.starterList,
            estimatedTotal: hobby.estimatedStarterCost,
          ),
          const SizedBox(height: 28),
          ChallengePlanView(
            hobby: hobby,
            state: challenge,
            onToggleDay: (day) => scope.onToggleChallengeDay(hobby.id, day),
          ),
          if (challenge != null) ...[
            const SizedBox(height: 22),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Back to browse'),
            ),
          ],
        ],
      ),
    );
  }
}

class _MetaStamp extends StatelessWidget {
  const _MetaStamp({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(8),
        border: AppTheme.outlineOf(context),
      ),
      child: Text(
        label,
        style: AppTheme.eyebrowOf(context, color: scheme.onSurface).copyWith(fontSize: 10, letterSpacing: 0.8),
      ),
    );
  }
}
