import 'package:flutter/material.dart';
import '../../l10n/app_strings.dart';
import '../../models/enums.dart';
import '../../models/match_model.dart';
import '../../models/team.dart';
import '../../theme/app_theme.dart';
import '../team_badge.dart';
import 'share_card_frame.dart';

/// صورة مشاركة لكل مباريات جولة واحدة — تعرض جميع المباريات دفعة واحدة
/// حتى لو لم تكن كلها ظاهرة على الشاشة (الفصل 11: أولاً)
class MatchesShareCard extends StatelessWidget {
  final String tournamentName;
  final String? tournamentLogoPath;
  final String primaryColorHex;
  final int round;
  final List<MatchModel> matches;
  final Team? Function(String) teamOf;

  const MatchesShareCard({
    super.key,
    required this.tournamentName,
    required this.primaryColorHex,
    required this.round,
    required this.matches,
    required this.teamOf,
  this.tournamentLogoPath,
  });

  @override
  Widget build(BuildContext context) {
    return ShareCardFrame(
      tournamentName: tournamentName,
      tournamentLogoPath: tournamentLogoPath,
      primaryColorHex: primaryColorHex,
      subtitle: context.trp('sharecard_matches_subtitle', [round, matches.length]),
      child: Wrap(
        spacing: 14,
        runSpacing: 14,
        children: matches.map((m) => _MatchRow(match: m, teamOf: teamOf, width: matches.length > 6 ? 480 : 1000)).toList(),
      ),
    );
  }
}

class _MatchRow extends StatelessWidget {
  final MatchModel match;
  final Team? Function(String) teamOf;
  final double width;
  const _MatchRow({required this.match, required this.teamOf, required this.width});

  @override
  Widget build(BuildContext context) {
    final home = teamOf(match.homeTeamId);
    final away = teamOf(match.awayTeamId);
    final played = match.status == MatchStatus.played;

    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: (played ? AppTheme.accentGreen : AppTheme.accentBlue).withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Expanded(child: _Side(team: home, alignEnd: true)),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 12),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.bgDarkest,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppTheme.accentGold.withValues(alpha: 0.5)),
            ),
            child: Text(
              played ? '${match.homeGoals} - ${match.awayGoals}' : 'VS',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppTheme.accentGold),
            ),
          ),
          Expanded(child: _Side(team: away, alignEnd: false)),
        ],
      ),
    );
  }
}

class _Side extends StatelessWidget {
  final Team? team;
  final bool alignEnd;
  const _Side({required this.team, required this.alignEnd});

  @override
  Widget build(BuildContext context) {
    final badge = TeamBadge(
      name: team?.name ?? '?',
      colorHex: team?.colorHex,
      flagEmoji: team?.flagEmoji,
      shortCode: team?.shortCode,
      secondaryColorHex: team?.secondaryColorHex,
      size: 34,
    );
    final label = Flexible(
      child: Text(
        team?.playerNameSnapshot ?? team?.name ?? '',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: alignEnd ? TextAlign.right : TextAlign.left,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white),
      ),
    );
    return Row(
      mainAxisAlignment: alignEnd ? MainAxisAlignment.end : MainAxisAlignment.start,
      children: alignEnd ? [label, const SizedBox(width: 8), badge] : [badge, const SizedBox(width: 8), label],
    );
  }
}
