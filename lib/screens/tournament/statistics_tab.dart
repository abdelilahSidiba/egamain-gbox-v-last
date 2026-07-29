import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/tournament_detail_provider.dart';
import '../../l10n/app_strings.dart';
import '../../models/enums.dart';
import '../../models/match_model.dart';
import '../../services/standings_calculator.dart';
import '../../theme/app_theme.dart';
import '../../widgets/design_system.dart';
import '../../widgets/motion.dart';
import '../../widgets/team_badge.dart';

/// تبويب الإحصائيات العامة للبطولة (الفصل 7.10)
class StatisticsTab extends StatelessWidget {
  const StatisticsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TournamentDetailProvider>();
    final stats = StandingsCalculator.computeGeneralStats(provider.matches);

    final totalMatches = stats['totalMatches'] as int;
    if (totalMatches == 0) {
      return Center(
          child: Text(context.tr('stats_none_yet'), style: TextStyle(color: AppTheme.textMutedOnBg(context))));
    }

    final biggestWin = stats['biggestWin'] as MatchModel?;
    final mostGoals = stats['mostGoalsMatch'] as MatchModel?;
    final leastGoals = stats['leastGoalsMatch'] as MatchModel?;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        EntranceFade(child: GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.8,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          children: [
            _StatCard(label: context.tr('stats_total_matches'), value: '$totalMatches', icon: Icons.sports_soccer),
            _StatCard(label: context.tr('stats_total_goals'), value: '${stats['totalGoals']}', icon: Icons.sports_score),
            _StatCard(
              label: context.tr('stats_avg_goals'),
              value: '${stats['averageGoalsPerMatch']}',
              icon: Icons.trending_up,
            ),
            _StatCard(
              label: context.tr('stats_remaining_matches'),
              value: '${provider.matches.where((m) => m.status == MatchStatus.notPlayed).length}',
              icon: Icons.hourglass_empty,
            ),
          ],
        )),
        const SizedBox(height: 20),
        if (biggestWin != null)
          _MatchHighlightCard(
            title: context.tr('stats_biggest_win'),
            match: biggestWin,
            provider: provider,
          ),
        if (mostGoals != null)
          _MatchHighlightCard(
            title: context.tr('stats_most_goals'),
            match: mostGoals,
            provider: provider,
          ),
        if (leastGoals != null)
          _MatchHighlightCard(
            title: context.tr('stats_least_goals'),
            match: leastGoals,
            provider: provider,
          ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const _StatCard({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return GlowCard(
      padding: const EdgeInsets.all(14),
      borderColor: AppTheme.accentBlue,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20, color: AppTheme.accentGold),
          const SizedBox(height: 6),
          Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppTheme.textOnBg(context))),
          Text(label, style: TextStyle(fontSize: 11, color: AppTheme.textMutedOnBg(context))),
        ],
      ),
    );
  }
}

class _MatchHighlightCard extends StatelessWidget {
  final String title;
  final MatchModel match;
  final TournamentDetailProvider provider;
  const _MatchHighlightCard({required this.title, required this.match, required this.provider});

  @override
  Widget build(BuildContext context) {
    final home = provider.teamById(match.homeTeamId);
    final away = provider.teamById(match.awayTeamId);
    if (home == null || away == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlowCard(
        borderColor: AppTheme.accentGold,
        child: Row(
          children: [
            TeamBadge(
              name: home.name,
              colorHex: home.colorHex,
              flagEmoji: home.flagEmoji,
              shortCode: home.shortCode,
              secondaryColorHex: home.secondaryColorHex,
              size: 36,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w800, color: AppTheme.accentGold, fontSize: 13)),
                  const SizedBox(height: 2),
                  Text('${home.playerNameSnapshot} × ${away.playerNameSnapshot}',
                      style: TextStyle(color: AppTheme.textOnBg(context), fontSize: 13)),
                ],
              ),
            ),
            Text('${match.homeGoals} - ${match.awayGoals}',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.textOnBg(context))),
          ],
        ),
      ),
    );
  }
}
