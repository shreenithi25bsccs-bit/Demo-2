import 'package:material_ui/material_ui.dart';

import '../../app/navigation.dart';
import '../../app/theme.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/mood_log_tile.dart';
import '../../widgets/section_header.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = HobbyHuntScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final logs = scope.logs.reversed.toList();
    final avgLift = logs.isEmpty
        ? 0.0
        : logs.map((l) => l.moodLift).reduce((a, b) => a + b) / logs.length;
    final avgEnjoy = logs.isEmpty
        ? 0.0
        : logs.map((l) => l.enjoyment).reduce((a, b) => a + b) / logs.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Check-in history')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          Row(
            children: [
              Expanded(
                child: _SummaryCard(
                  label: 'SESSIONS',
                  value: '${logs.length}',
                  color: scheme.surfaceContainerLowest,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SummaryCard(
                  label: 'AVG MOOD LIFT',
                  value: '${avgLift >= 0 ? '+' : ''}${avgLift.toStringAsFixed(1)}',
                  color: scheme.primaryContainer,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SummaryCard(
                  label: 'AVG ENJOY',
                  value: '${avgEnjoy.toStringAsFixed(1)}/5',
                  color: scheme.secondaryContainer,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const SectionHeader(title: 'All entries', subtitle: 'NEWEST FIRST · STORED ONLY ON THIS DEVICE'),
          const SizedBox(height: 12),
          if (logs.isEmpty)
            const EmptyState(
              emoji: '📔',
              title: 'Nothing logged yet',
              subtitle: 'Your check-ins will appear here after your first session.',
            )
          else
            for (final log in logs) ...[
              MoodLogTile(log: log, onDelete: () => scope.onRemoveLog(log.id)),
              const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
        border: AppTheme.outlineOf(context),
        boxShadow: AppTheme.cardShadowOf(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTheme.eyebrowOf(context).copyWith(fontSize: 8)),
          const SizedBox(height: 6),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900, letterSpacing: -0.5),
          ),
        ],
      ),
    );
  }
}
