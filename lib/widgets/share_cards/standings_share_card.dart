import 'package:flutter/material.dart';
import '../../l10n/app_strings.dart';
import '../../models/standing_entry.dart';
import '../../models/team.dart';
import '../../theme/app_theme.dart';
import '../team_badge.dart';
import 'share_card_frame.dart';

/// مجموعة بيانات جدول ترتيب واحد (مجموعة أو دوري كامل) لعرضها داخل الصورة
class StandingsCardGroup {
  final String? groupName; // null إن كانت البطولة دوريًا بلا مجموعات
  final List<String> ranked;
  final Map<String, StandingEntry> table;
  final List<Team> teams;
  final int? qualifiersCount;

  StandingsCardGroup({
    required this.ranked,
    required this.table,
    required this.teams,
    this.groupName,
    this.qualifiersCount,
  });
}

/// صورة مشاركة لجدول الترتيب — تدعم عرض مجموعة واحدة أو كل المجموعات معًا
/// دفعة واحدة داخل نفس الصورة (الفصل 11: ثانيًا/ثالثًا)
class StandingsShareCard extends StatelessWidget {
  final String tournamentName;
  final String? tournamentLogoPath;
  final String primaryColorHex;
  final List<StandingsCardGroup> groups;

  const StandingsShareCard({
    super.key,
    required this.tournamentName,
    required this.primaryColorHex,
    required this.groups,
    this.tournamentLogoPath,
  });

  @override
  Widget build(BuildContext context) {
    return ShareCardFrame(
      tournamentName: tournamentName,
      tournamentLogoPath: tournamentLogoPath,
      primaryColorHex: primaryColorHex,
      subtitle: groups.length > 1
          ? context.trp('sharecard_standings_subtitle_multi', [groups.length])
          : context.tr('sharecard_standings_subtitle_single'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (int i = 0; i < groups.length; i++) ...[
            if (groups[i].groupName != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 10, top: 6),
                child: Text(context.trp('standings_group_label', [groups[i].groupName]),
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: AppTheme.accentGold)),
              ),
            _GroupTable(group: groups[i]),
            if (i < groups.length - 1) const SizedBox(height: 18),
          ],
        ],
      ),
    );
  }
}

class _GroupTable extends StatelessWidget {
  final StandingsCardGroup group;
  const _GroupTable({required this.group});

  Color? _rowColor(int position) {
    if (group.qualifiersCount != null && position <= group.qualifiersCount!) {
      return AppTheme.accentGreen.withValues(alpha: 0.16);
    }
    if (position == 1) return Colors.amber.withValues(alpha: 0.18);
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        children: [
          _HeaderRow(),
          for (int i = 0; i < group.ranked.length; i++)
            _Row(
              position: i + 1,
              entry: group.table[group.ranked[i]]!,
              team: group.teams.firstWhere((t) => t.id == group.ranked[i]),
              bgColor: _rowColor(i + 1),
            ),
        ],
      ),
    );
  }
}

class _HeaderRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const style = TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppTheme.accentGold);
    final labels = [
      context.tr('col_played'),
      context.tr('col_won'),
      context.tr('col_drawn'),
      context.tr('col_lost'),
      context.tr('col_gf'),
      context.tr('col_ga'),
      context.tr('col_gd'),
      context.tr('col_points'),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          const SizedBox(width: 26, child: Text('#', style: style)),
          Expanded(flex: 4, child: Text(context.tr('col_player'), style: style)),
          for (final label in labels)
            SizedBox(width: 40, child: Center(child: Text(label, style: style))),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final int position;
  final StandingEntry entry;
  final Team team;
  final Color? bgColor;
  const _Row({required this.position, required this.entry, required this.team, required this.bgColor});

  @override
  Widget build(BuildContext context) {
    const cellStyle = TextStyle(fontSize: 12, color: Colors.white);
    return Container(
      color: bgColor,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          SizedBox(width: 26, child: Text('$position', style: cellStyle)),
          Expanded(
            flex: 4,
            child: Row(
              children: [
                TeamBadge(
                  name: team.name,
                  colorHex: team.colorHex,
                  flagEmoji: team.flagEmoji,
                  shortCode: team.shortCode,
                  secondaryColorHex: team.secondaryColorHex,
                  size: 22,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(team.playerNameSnapshot ?? team.name,
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: cellStyle),
                ),
              ],
            ),
          ),
          SizedBox(width: 40, child: Center(child: Text('${entry.played}', style: cellStyle))),
          SizedBox(width: 40, child: Center(child: Text('${entry.won}', style: cellStyle))),
          SizedBox(width: 40, child: Center(child: Text('${entry.drawn}', style: cellStyle))),
          SizedBox(width: 40, child: Center(child: Text('${entry.lost}', style: cellStyle))),
          SizedBox(width: 40, child: Center(child: Text('${entry.goalsFor}', style: cellStyle))),
          SizedBox(width: 40, child: Center(child: Text('${entry.goalsAgainst}', style: cellStyle))),
          SizedBox(width: 40, child: Center(child: Text('${entry.goalDifference}', style: cellStyle))),
          SizedBox(
            width: 40,
            child: Center(
              child: Text('${entry.points}',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: AppTheme.accentGold)),
            ),
          ),
        ],
      ),
    );
  }
}
