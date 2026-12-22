import 'package:material_ui/material_ui.dart';

import '../../app/navigation.dart';
import '../../app/theme.dart';
import '../../data/hobby_catalog.dart';
import '../../models/mood_log.dart';
import '../../screens/log/history_screen.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/feeling_tags.dart';
import '../../widgets/mood_log_tile.dart';
import '../../widgets/mood_scale.dart';
import '../../widgets/section_header.dart';

class MoodLogScreen extends StatefulWidget {
  const MoodLogScreen({super.key});

  @override
  State<MoodLogScreen> createState() => _MoodLogScreenState();
}

class _MoodLogScreenState extends State<MoodLogScreen> {
  late String _hobbyId;
  int _moodBefore = 3;
  int _moodAfter = 3;
  int _energy = 3;
  int _enjoyment = 3;
  final Set<String> _tags = {};
  final TextEditingController _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _hobbyId = hobbyCatalog.first.id;
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save(HobbyHuntScope scope) async {
    final challenge = scope.challenges.where((c) => c.hobbyId == _hobbyId).firstOrNull;
    final log = MoodLog(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      hobbyId: _hobbyId,
      dayNumber: challenge?.nextDay ?? 1,
      timestamp: DateTime.now(),
      moodBefore: _moodBefore,
      moodAfter: _moodAfter,
      energy: _energy,
      enjoyment: _enjoyment,
      tags: _tags.toList(),
      note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
    );
    await scope.onAddLog(log);
    if (!mounted) return;
    setState(() {
      _moodBefore = 3;
      _moodAfter = 3;
      _energy = 3;
      _enjoyment = 3;
      _tags.clear();
      _noteController.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Check-in saved â€” thanks for noticing how it felt âœ¨')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scope = HobbyHuntScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final recent = scope.logs.reversed.take(3).toList();
    final activeIds = scope.challenges.map((c) => c.hobbyId).toSet();
    final options = [
      ...hobbyCatalog.where((h) => activeIds.contains(h.id)),
      ...hobbyCatalog.where((h) => !activeIds.contains(h.id)),
    ];
    if (!options.any((h) => h.id == _hobbyId)) _hobbyId = options.first.id;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
      children: [
        Text(
          'Mood Check-In',
          style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900, letterSpacing: -1),
        ),
        const SizedBox(height: 4),
        Text('30 SECONDS Â· NOTICE WHAT HELPS', style: AppTheme.eyebrowOf(context)),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(16),
            border: AppTheme.outlineOf(context, 2),
            boxShadow: AppTheme.cardShadowOf(context),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('WHICH ACTIVITY?', style: AppTheme.eyebrowOf(context)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _hobbyId,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: scheme.surfaceContainerLow,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: scheme.outline, width: 1.5),
                  ),
                ),
                items: [
                  for (final hobby in options)
                    DropdownMenuItem(
                      value: hobby.id,
                      child: Text('${hobby.emoji}  ${hobby.name}'),
                    ),
                ],
                onChanged: (value) => setState(() => _hobbyId = value ?? _hobbyId),
              ),
              const SizedBox(height: 20),
              MoodScale(
                label: 'Mood before',
                value: _moodBefore,
                onChanged: (v) => setState(() => _moodBefore = v),
                lowLabel: 'LOW',
                highLabel: 'GOOD',
              ),
              const SizedBox(height: 18),
              MoodScale(
                label: 'Mood after',
                value: _moodAfter,
                onChanged: (v) => setState(() => _moodAfter = v),
                lowLabel: 'LOW',
                highLabel: 'GOOD',
              ),
              const SizedBox(height: 18),
              MoodScale(
                label: 'Energy afterwards',
                value: _energy,
                onChanged: (v) => setState(() => _energy = v),
                lowLabel: 'DRAINED',
                highLabel: 'LIFTED',
              ),
              const SizedBox(height: 18),
              MoodScale(
                label: 'Enjoyment',
                value: _enjoyment,
                onChanged: (v) => setState(() => _enjoyment = v),
                lowLabel: 'NOT FOR ME',
                highLabel: 'LOVED IT',
              ),
              const SizedBox(height: 20),
              Text('HOW DID IT FEEL?', style: AppTheme.eyebrowOf(context)),
              const SizedBox(height: 10),
              FeelingTags(
                selected: _tags,
                onToggle: (tag) => setState(() {
                  if (!_tags.remove(tag)) _tags.add(tag);
                }),
              ),
              const SizedBox(height: 18),
              TextField(
                controller: _noteController,
                maxLines: 2,
                decoration: const InputDecoration(
                  hintText: 'Optional note â€” what worked or what would you change?',
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => _save(scope),
                  icon: const Icon(Icons.check),
                  label: const Text('Save check-in'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SectionHeader(
          title: 'Recent check-ins',
          subtitle: '${scope.logs.length} TOTAL Â· PRIVATE ON THIS DEVICE',
          action: scope.logs.isEmpty
              ? null
              : OutlinedButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const HistoryScreen()),
                  ),
                  child: const Text('All'),
                ),
        ),
        const SizedBox(height: 12),
        if (recent.isEmpty)
          const EmptyState(
            emoji: 'ðŸ“”',
            title: 'No check-ins yet',
            subtitle: 'After trying a hobby, log how it felt to see what suits you.',
          )
        else
          for (final log in recent) ...[
            MoodLogTile(log: log, onDelete: () => scope.onRemoveLog(log.id)),
            const SizedBox(height: 10),
          ],
      ],
    );
  }
}
