import 'package:flutter/material.dart';
import '../../l10n/app_strings.dart';
import '../../models/enums.dart';
import '../../models/match_model.dart';
import '../../models/team.dart';
import '../../theme/app_theme.dart';
import '../team_badge.dart';
import 'share_card_frame.dart';

const _stageOrder = [
  TournamentStage.playoff,
  TournamentStage.roundOf32,
  TournamentStage.roundOf16,
  TournamentStage.quarterFinal,
  TournamentStage.semiFinal,
  TournamentStage.final_,
];

String _stageLabel(BuildContext context, TournamentStage stage) {
  switch (stage) {
    case TournamentStage.playoff:
      return context.tr('stage_playoff');
    case TournamentStage.roundOf32:
      return context.tr('stage_r32');
    case TournamentStage.roundOf16:
      return context.tr('stage_r16');
    case TournamentStage.quarterFinal:
      return context.tr('stage_qf');
    case TournamentStage.semiFinal:
      return context.tr('stage_sf');
    case TournamentStage.final_:
      return context.tr('stage_final');
    default:
      return '';
  }
}

/// صورة مشاركة لشجرة خروج المغلوب الكاملة — كل الأدوار حتى النهائي
/// والكأس، مهما كان عددها، داخل صورة واحدة كبيرة (الفصل 11: رابعًا)
class BracketShareCard extends StatelessWidget {
  final String tournamentName;
  final String? tournamentLogoPath;
  final String primaryColorHex;
  final List<MatchModel> knockoutMatches;
  final Team? Function(String) teamOf;

  const BracketShareCard({
    super.key,
    required this.tournamentName,
    required this.primaryColorHex,
    required this.knockoutMatches,
    required this.teamOf,
    this.tournamentLogoPath,
  });

  @override
  Widget build(BuildContext context) {
    final columns = <(TournamentStage, List<MatchModel>)>[];
    for (final stage in _stageOrder) {
      final ms = knockoutMatches.where((m) => m.stage == stage && !m.isBye).toList();
      if (ms.isNotEmpty) columns.add((stage, ms));
    }

    return ShareCardFrame(
      tournamentName: tournamentName,
      tournamentLogoPath: tournamentLogoPath,
      primaryColorHex: primaryColorHex,
      subtitle: context.tr('sharecard_bracket_subtitle'),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (stage, matches) in columns) ...[
              _StageColumn(stage: stage, matches: matches, teamOf: teamOf),
              const SizedBox(width: 24),
            ],
          ],
        ),
      ),
    );
  }
}

class _StageColumn extends StatelessWidget {
  final TournamentStage stage;
  final List<MatchModel> matches;
  final Team? Function(String) teamOf;
  const _StageColumn({required this.stage, required this.matches, required this.teamOf});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(_stageLabel(context, stage),
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: AppTheme.accentGold)),
        const SizedBox(height: 12),
        for (final m in matches) ...[
          _BracketMatchCard(match: m, teamOf: teamOf),
          const SizedBox(height: 14),
        ],
      ],
    );
  }
}

class _BracketMatchCard extends StatelessWidget {
  final MatchModel match;
  final Team? Function(String) teamOf;
  const _BracketMatchCard({required this.match, required this.teamOf});

  @override
  Widget build(BuildContext context) {
    final home = teamOf(match.homeTeamId);
    final away = teamOf(match.awayTeamId);
    final winnerId = match.status == MatchStatus.played ? match.winnerTeamId : null;

    return Container(
      width: 190,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.accentBlue.withValues(alpha: 0.4)),
      ),
      child: Column(
        children: [
          _BracketSide(team: home, isWinner: winnerId != null && winnerId == home?.id),
          const Divider(height: 12, color: Colors.white24),
          _BracketSide(team: away, isWinner: winnerId != null && winnerId == away?.id),
        ],
      ),
    );
  }
}

class _BracketSide extends StatelessWidget {
  final Team? team;
  final bool isWinner;
  const _BracketSide({required this.team, required this.isWinner});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        TeamBadge(
          name: team?.name ?? '?',
          colorHex: team?.colorHex,
          flagEmoji: team?.flagEmoji,
          shortCode: team?.shortCode,
          secondaryColorHex: team?.secondaryColorHex,
          size: 24,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            team?.playerNameSnapshot ?? team?.name ?? '—',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isWinner ? FontWeight.w900 : FontWeight.w500,
              color: isWinner ? AppTheme.accentGold : Colors.white70,
            ),
          ),
        ),
      ],
    );
  }
}
