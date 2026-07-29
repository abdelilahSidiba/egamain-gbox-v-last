import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/tournament_detail_provider.dart';
import '../../l10n/app_strings.dart';
import '../../models/enums.dart';
import '../../models/tournament.dart';
import '../../models/match_model.dart';
import '../../services/standings_calculator.dart';
import '../../theme/app_theme.dart';
import '../../widgets/backgrounds.dart';
import '../../widgets/design_system.dart';
import '../../widgets/motion.dart';
import '../../widgets/team_badge.dart';

/// تبويب "الرئيسية" داخل البطولة — ملخص سريع (الفصل 9.5)
class TournamentHomeTab extends StatelessWidget {
  const TournamentHomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TournamentDetailProvider>();
    final tournament = provider.tournament;
    if (tournament == null) return const SizedBox.shrink();

    final color = AppTheme.colorFromHex(tournament.primaryColorHex);
    final nextMatch = provider.matches
        .where((m) => m.status == MatchStatus.notPlayed && !m.isBye)
        .toList();
    nextMatch.sort((a, b) => a.round.compareTo(b.round));

    final generalStats = StandingsCalculator.computeGeneralStats(provider.matches);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        EntranceFade(
          child: _IdentityCard(color: color, progressPercent: tournament.progressPercent, tournament: tournament),
        ),
        const SizedBox(height: 16),
        if (nextMatch.isNotEmpty)
          EntranceFade(
            delay: const Duration(milliseconds: 60),
            child: _NextMatchCard(match: nextMatch.first, provider: provider),
          ),
        const SizedBox(height: 16),
        EntranceFade(
          delay: const Duration(milliseconds: 120),
          child: _QuickStatsCard(
            stats: generalStats,
            remaining: provider.matches.where((m) => m.status == MatchStatus.notPlayed).length,
          ),
        ),
      ],
    );
  }
}

class _IdentityCard extends StatelessWidget {
  final Color color;
  final double progressPercent;
  final Tournament tournament;
  const _IdentityCard({required this.color, required this.progressPercent, required this.tournament});

  String get _statusLabel {
    switch (tournament.status) {
      case TournamentStatus.notStarted:
        return '🟡 لم تبدأ';
      case TournamentStatus.ongoing:
        return '🟢 البطولة جارية';
      case TournamentStatus.finished:
        return '🔵 انتهت البطولة';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [color, color.withValues(alpha: 0.7)]),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              TeamBadge(
                name: tournament.name,
                colorHex: tournament.primaryColorHex,
                photoPath: tournament.logoAssetPath,
                size: 48,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tournament.name,
                        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    Text(_statusLabel, style: const TextStyle(color: Colors.white70, fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progressPercent / 100,
              minHeight: 8,
              backgroundColor: Colors.white24,
              valueColor: const AlwaysStoppedAnimation(Colors.white),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${tournament.currentRound} / ${tournament.totalRounds} جولة (${progressPercent.toStringAsFixed(0)}%)',
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _NextMatchCard extends StatelessWidget {
  final MatchModel match;
  final TournamentDetailProvider provider;
  const _NextMatchCard({required this.match, required this.provider});

  @override
  Widget build(BuildContext context) {
    final home = provider.teamById(match.homeTeamId);
    final away = provider.teamById(match.awayTeamId);
    if (home == null || away == null) return const SizedBox.shrink();

    return GlowCard(
      borderColor: AppTheme.accentBlue,
      child: Column(
        children: [
          Text(context.tr('home_next_match'),
              style: TextStyle(fontWeight: FontWeight.w800, color: AppTheme.accentBlue)),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Column(children: [
                TeamBadge(
                  name: home.name,
                  colorHex: home.colorHex,
                  flagEmoji: home.flagEmoji,
                  shortCode: home.shortCode,
                  secondaryColorHex: home.secondaryColorHex,
                  size: 44,
                ),
                const SizedBox(height: 4),
                Text(home.playerNameSnapshot ?? '', style: const TextStyle(color: Colors.white, fontSize: 12)),
              ]),
              Text('×', style: TextStyle(fontSize: 20, color: AppTheme.textMutedOnBg(context))),
              Column(children: [
                TeamBadge(
                  name: away.name,
                  colorHex: away.colorHex,
                  flagEmoji: away.flagEmoji,
                  shortCode: away.shortCode,
                  secondaryColorHex: away.secondaryColorHex,
                  size: 44,
                ),
                const SizedBox(height: 4),
                Text(away.playerNameSnapshot ?? '', style: const TextStyle(color: Colors.white, fontSize: 12)),
              ]),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickStatsCard extends StatelessWidget {
  final Map<String, dynamic> stats;
  final int remaining;
  const _QuickStatsCard({required this.stats, required this.remaining});

  @override
  Widget build(BuildContext context) {
    return GlowCard(
      borderColor: AppTheme.accentGold,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _MiniStat(label: context.tr('home_stat_matches'), value: '${stats['totalMatches']}'),
          _MiniStat(label: context.tr('home_stat_goals'), value: '${stats['totalGoals']}'),
          _MiniStat(label: context.tr('home_stat_remaining'), value: '$remaining'),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  const _MiniStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppTheme.accentGold)),
        Text(label, style: TextStyle(fontSize: 12, color: AppTheme.textMutedOnBg(context))),
      ],
    );
  }
}
