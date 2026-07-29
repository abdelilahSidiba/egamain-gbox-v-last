import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/tournament_detail_provider.dart';
import '../../l10n/app_strings.dart';
import '../../models/enums.dart';
import '../../models/match_model.dart';
import '../../models/standing_entry.dart';
import '../../models/team.dart';
import '../../models/tournament.dart';
import '../../services/standings_calculator.dart';
import '../../theme/app_theme.dart';
import '../../widgets/design_system.dart';
import '../../widgets/motion.dart';
import '../../widgets/share_cards/standings_share_card.dart';
import '../../widgets/team_badge.dart';
import '../share/share_preview_screen.dart';

/// تبويب جدول الترتيب (الفصل 7.3 / 7.4) — يدعم مجموعات متعددة (الفصل 7.7)
/// مع وضعَي عرض: مجموعة واحدة في كل مرة، أو كل المجموعات دفعة واحدة.
class StandingsTab extends StatefulWidget {
  const StandingsTab({super.key});

  @override
  State<StandingsTab> createState() => _StandingsTabState();
}

class _StandingsTabState extends State<StandingsTab> with AutomaticKeepAliveClientMixin {
  String? _selectedGroup;
  bool _showAllGroups = false;

  @override
  bool get wantKeepAlive => true;


  ({List<String> ranked, Map<String, StandingEntry> table, List<Team> teams}) _computeFor(
    TournamentDetailProvider provider,
    Tournament tournament,
    String? groupName,
  ) {
    final teams = groupName == null
        ? provider.teams
        : provider.teams.where((t) => t.groupName == groupName).toList();
    final matches = groupName == null
        ? provider.matches.where((m) => m.stage == TournamentStage.leagueStage).toList()
        : provider.matches
            .where((m) => m.stage == TournamentStage.groupStage && m.groupName == groupName)
            .toList();

    final table = StandingsCalculator.calculate(
      teamIds: teams.map((t) => t.id).toList(),
      matches: matches,
      rules: tournament.rules,
    );
    final ranked = StandingsCalculator.sortStandings(
      table: table,
      allMatchesForHeadToHead: matches,
      rules: tournament.rules,
    );
    return (ranked: ranked, table: table, teams: teams);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final provider = context.watch<TournamentDetailProvider>();
    final tournament = provider.tournament;
    if (tournament == null) return const SizedBox.shrink();

    final groupNames = provider.groupNames;
    final hasGroups = groupNames.isNotEmpty;

    // بطولات الكأس المحضة لا تحتاج جدول ترتيب (الفصل 7.9)
    if (tournament.format == TournamentFormat.cup) {
      return Center(
        child: Text(context.tr('standings_no_table_cup'), style: TextStyle(color: AppTheme.textMutedOnBg(context))),
      );
    }

    final isSwissFormat = tournament.format == TournamentFormat.swissThenKnockout;

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: PressableScale(
        onTap: () => _openShareCard(context, provider, tournament, groupNames, hasGroups, isSwissFormat),
        child: FloatingActionButton(
          heroTag: 'share_standings',
          onPressed: () => _openShareCard(context, provider, tournament, groupNames, hasGroups, isSwissFormat),
          child: const Icon(Icons.ios_share_rounded),
        ),
      ),
      body: Column(
      children: [
        if (hasGroups)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 42,
                    child: _showAllGroups
                        ? const SizedBox.shrink()
                        : ListView(
                            scrollDirection: Axis.horizontal,
                            children: groupNames.map((g) {
                              final selected = g == _selectedGroup || (_selectedGroup == null && g == groupNames.first);
                              return Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 4),
                                child: ChoiceChip(
                                  label: Text(context.trp('standings_group_label', [g])),
                                  selected: selected,
                                  onSelected: (_) => setState(() => _selectedGroup = g),
                                ),
                              );
                            }).toList(),
                          ),
                  ),
                ),
                IconButton(
                  icon: Icon(_showAllGroups ? Icons.view_agenda_outlined : Icons.view_list_outlined),
                  tooltip: _showAllGroups ? context.tr('standings_view_single') : context.tr('standings_view_all'),
                  onPressed: () => setState(() => _showAllGroups = !_showAllGroups),
                ),
              ],
            ),
          ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: hasGroups && _showAllGroups
                ? Column(
                    children: [
                      for (int i = 0; i < groupNames.length; i++)
                        EntranceFade(
                          delay: Duration(milliseconds: 60 * i),
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 6, right: 4),
                                  child: Text(context.trp('standings_group_label', [groupNames[i]]),
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w800, fontSize: 14, color: AppTheme.accentGold)),
                                ),
                                GlowCard(
                                  padding: const EdgeInsets.symmetric(vertical: 4),
                                  child: Builder(builder: (context) {
                                    final r = _computeFor(provider, tournament, groupNames[i]);
                                    return _StandingsTable(
                                      ranked: r.ranked,
                                      table: r.table,
                                      teams: r.teams,
                                      qualifiersCount: tournament.rules.qualifiersPerGroup,
                                      isSwissFormat: false,
                                    );
                                  }),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  )
                : EntranceFade(
                    child: Builder(builder: (context) {
                      final activeGroup = hasGroups ? (_selectedGroup ?? groupNames.first) : null;
                      final r = _computeFor(provider, tournament, activeGroup);
                      return GlowCard(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: _StandingsTable(
                          ranked: r.ranked,
                          table: r.table,
                          teams: r.teams,
                          qualifiersCount: hasGroups ? tournament.rules.qualifiersPerGroup : null,
                          isSwissFormat: isSwissFormat,
                        ),
                      );
                    }),
                  ),
          ),
        ),
      ],
      ),
    );
  }

  void _openShareCard(
    BuildContext context,
    TournamentDetailProvider provider,
    Tournament tournament,
    List<String> groupNames,
    bool hasGroups,
    bool isSwissFormat,
  ) {
    final cardGroups = <StandingsCardGroup>[];
    if (hasGroups && _showAllGroups) {
      for (final g in groupNames) {
        final r = _computeFor(provider, tournament, g);
        cardGroups.add(StandingsCardGroup(
          groupName: g,
          ranked: r.ranked,
          table: r.table,
          teams: r.teams,
          qualifiersCount: tournament.rules.qualifiersPerGroup,
        ));
      }
    } else {
      final activeGroup = hasGroups ? (_selectedGroup ?? groupNames.first) : null;
      final r = _computeFor(provider, tournament, activeGroup);
      cardGroups.add(StandingsCardGroup(
        groupName: activeGroup,
        ranked: r.ranked,
        table: r.table,
        teams: r.teams,
        qualifiersCount: hasGroups ? tournament.rules.qualifiersPerGroup : null,
      ));
    }

    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => SharePreviewScreen(
        fileName: 'eGaming_standings',
        cardBuilder: () => StandingsShareCard(
          tournamentName: tournament.name,
          tournamentLogoPath: tournament.logoAssetPath,
          primaryColorHex: tournament.primaryColorHex,
          groups: cardGroups,
        ),
      ),
    ));
  }
}

class _StandingsTable extends StatelessWidget {
  final List<String> ranked;
  final Map<String, StandingEntry> table;
  final List<Team> teams;
  final int? qualifiersCount;
  final bool isSwissFormat;

  const _StandingsTable({
    required this.ranked,
    required this.table,
    required this.teams,
    required this.qualifiersCount,
    required this.isSwissFormat,
  });

  Color? _rowColor(int position, int total) {
    if (isSwissFormat) {
      if (position <= 8) return Colors.green.withValues(alpha: 0.12);
      if (position <= 24) return Colors.orange.withValues(alpha: 0.12);
      return Colors.red.withValues(alpha: 0.08);
    }
    if (qualifiersCount != null) {
      if (position <= qualifiersCount!) return Colors.green.withValues(alpha: 0.12);
    }
    if (position == 1) return Colors.amber.withValues(alpha: 0.15);
    if (position == 2) return Colors.grey.withValues(alpha: 0.15);
    if (position == 3) return const Color(0xFFCD7F32).withValues(alpha: 0.12);
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columnSpacing: 16,
        columns: [
          const DataColumn(label: Text('#')),
          DataColumn(label: Text(context.tr('col_player'))),
          DataColumn(label: Text(context.tr('col_played'))),
          DataColumn(label: Text(context.tr('col_won'))),
          DataColumn(label: Text(context.tr('col_drawn'))),
          DataColumn(label: Text(context.tr('col_lost'))),
          DataColumn(label: Text(context.tr('col_gf'))),
          DataColumn(label: Text(context.tr('col_ga'))),
          DataColumn(label: Text(context.tr('col_gd'))),
          DataColumn(label: Text(context.tr('col_points'))),
        ],
        rows: List.generate(ranked.length, (index) {
          final teamId = ranked[index];
          final entry = table[teamId]!;
          final team = teams.firstWhere((t) => t.id == teamId);
          final position = index + 1;

          return DataRow(
            color: WidgetStateProperty.all(_rowColor(position, ranked.length)),
            cells: [
              DataCell(Text('$position')),
              DataCell(Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TeamBadge(
                    name: team.name,
                    colorHex: team.colorHex,
                    flagEmoji: team.flagEmoji,
                    shortCode: team.shortCode,
                    secondaryColorHex: team.secondaryColorHex,
                    size: 26,
                  ),
                  const SizedBox(width: 6),
                  Text(team.playerNameSnapshot ?? ''),
                ],
              )),
              DataCell(Text('${entry.played}')),
              DataCell(Text('${entry.won}')),
              DataCell(Text('${entry.drawn}')),
              DataCell(Text('${entry.lost}')),
              DataCell(Text('${entry.goalsFor}')),
              DataCell(Text('${entry.goalsAgainst}')),
              DataCell(Text('${entry.goalDifference}')),
              DataCell(Text('${entry.points}', style: const TextStyle(fontWeight: FontWeight.bold))),
            ],
          );
        }),
      ),
    );
  }
}
