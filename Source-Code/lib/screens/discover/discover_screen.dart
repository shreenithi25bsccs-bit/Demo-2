import 'package:material_ui/material_ui.dart';

import '../../app/navigation.dart';
import '../../app/theme.dart';
import '../../data/hobby_catalog.dart';
import '../../models/hobby.dart';
import '../../models/quiz_profile.dart';
import '../../screens/discover/hobby_detail_screen.dart';
import '../../screens/onboarding/quiz_screen.dart';
import '../../screens/onboarding/results_screen.dart';
import '../../services/recommendation_service.dart';
import '../../widgets/dashboard_hobby_card.dart';
import '../../widgets/section_header.dart';
import '../../widgets/welcome_banner.dart';

/// The dashboard: warm welcome, functional hobby search, today's pick and cards.
class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  String _category = 'All';
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  final GlobalKey _cardsKey = GlobalKey();

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  List<String> get _categories => [
        'All',
        ...hobbyCatalog.map((h) => h.category).toSet(),
      ];

  static bool matchesQuery(Hobby hobby, String rawQuery) {
    final terms = rawQuery
        .trim()
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((t) => t.isNotEmpty)
        .toList();
    if (terms.isEmpty) return true;
    final haystack = [
      hobby.name,
      hobby.category,
      hobby.tagline,
      hobby.description,
      hobby.energy,
      hobby.costLevel,
      hobby.setting,
      hobby.sociality,
      ...hobby.styles,
      ...hobby.starterList.map((item) => item.name),
      ...hobby.challengeDays,
    ].join(' ').toLowerCase();
    return terms.every(haystack.contains);
  }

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

  void _openHobby(BuildContext context, Hobby hobby) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => HobbyDetailScreen(hobby: hobby)),
    );
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() => _category = 'All');
  }

  @override
  Widget build(BuildContext context) {
    final scope = HobbyHuntScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final query = _searchController.text.trim();
    final isFiltering = query.isNotEmpty || _category != 'All';
    final matches = scope.profile == null
        ? <String, int>{}
        : {
            for (final match in recommend(
              scope.profile!,
              logs: scope.logs,
              challenges: scope.challenges,
            ))
              match.hobby.id: match.matchPercent,
          };
    final ranked = [...hobbyCatalog]
      ..sort((a, b) => (matches[b.id] ?? 0).compareTo(matches[a.id] ?? 0));
    final featured = ranked.first;
    final featuredMatch = matches[featured.id];
    final visible = hobbyCatalog.where((hobby) {
      final categoryOk = _category == 'All' || hobby.category == _category;
      return categoryOk && matchesQuery(hobby, query);
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 30),
      children: [
        WelcomeBanner(
          profileTaken: scope.profile != null,
          logCount: scope.logs.length,
          challengeCount: scope.challenges.length,
          featuredCount: hobbyCatalog.length,
          onQuiz: () => _openQuiz(context, scope),
          onToggleTheme: scope.onToggleTheme,
          isDark: scope.themeMode == ThemeMode.dark,
          onBrowse: () {
            _searchFocus.unfocus();
            final ctx = _cardsKey.currentContext;
            if (ctx != null) {
              Scrollable.ensureVisible(
                ctx,
                duration: const Duration(milliseconds: 350),
                alignment: 0.05,
              );
            }
          },
        ),
        const SizedBox(height: 24),
        KeyedSubtree(
          key: _cardsKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                title: 'Find a hobby',
                subtitle: 'SEARCH BY NAME, MOOD, COST OR SUPPLIES',
                action: isFiltering
                    ? TextButton(
                        onPressed: _resetFilters,
                        child: const Text('Reset'),
                      )
                    : null,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _searchController,
                focusNode: _searchFocus,
                textInputAction: TextInputAction.search,
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _searchFocus.unfocus(),
                decoration: InputDecoration(
                  hintText: 'Try "baking", "calm", "free" or "outdoor"',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                          icon: const Icon(Icons.close),
                        ),
                ),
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
              const SizedBox(height: 8),
              Text(
                '${visible.length} OF ${hobbyCatalog.length} HOBBIES'
                '${isFiltering ? ' MATCHING' : ' IN THE FIELD GUIDE'}',
                style: AppTheme.eyebrowOf(context).copyWith(fontSize: 9),
              ),
            ],
          ),
        ),
        if (!isFiltering) ...[
          const SizedBox(height: 24),
          const SectionHeader(
            title: "Today's pick",
            subtitle: 'A GENTLE PLACE TO BEGIN',
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Color(featured.accentHex).withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(18),
              border: AppTheme.outlineOf(context, 2),
              boxShadow: AppTheme.cardShadowOf(context),
            ),
            child: Row(
              children: [
                Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(16),
                    border: AppTheme.outlineOf(context, 1.5),
                  ),
                  alignment: Alignment.center,
                  child: Text(featured.emoji, style: const TextStyle(fontSize: 36)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppTheme.coral,
                              borderRadius: BorderRadius.circular(7),
                              border: AppTheme.outlineOf(context, 1),
                            ),
                            child: Text(
                              'TODAY\'S PICK',
                              style: AppTheme.eyebrowOf(context, color: AppTheme.ink)
                                  .copyWith(fontSize: 9, letterSpacing: 0.8),
                            ),
                          ),
                          if (featuredMatch != null) ...[
                            const SizedBox(width: 8),
                            Text(
                              '$featuredMatch% MATCH',
                              style: AppTheme.eyebrowOf(context, color: scheme.onSurface)
                                  .copyWith(fontSize: 9, letterSpacing: 0.8),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        featured.name,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        featured.tagline,
                        style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: () => _openHobby(context, featured),
                        icon: const Icon(Icons.arrow_forward, size: 18),
                        label: const Text('Open 7-day plan'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 24),
        const SectionHeader(
          title: 'Explore the field guide',
          subtitle: 'CHOOSE A SMALL START · NO SKILL NEEDED',
        ),
        const SizedBox(height: 14),
        if (visible.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(26),
              child: Column(
                children: [
                  const Text('🔎', style: TextStyle(fontSize: 34)),
                  const SizedBox(height: 10),
                  Text(
                    'No hobbies match that search',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Try a different word or switch back to All categories.',
                    style: theme.textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 14),
                  OutlinedButton(
                    onPressed: _resetFilters,
                    child: const Text('Reset filters'),
                  ),
                ],
              ),
            ),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 680 ? 2 : 1;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: visible.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  mainAxisExtent: columns == 2 ? 240 : 222,
                ),
                itemBuilder: (context, i) {
                  final hobby = visible[i];
                  return DashboardHobbyCard(
                    hobby: hobby,
                    index: i + 1,
                    matchPercent: matches[hobby.id],
                    onTap: () => _openHobby(context, hobby),
                  );
                },
              );
            },
          ),
      ],
    );
  }
}
