import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/tournament_detail_provider.dart';
import '../../l10n/app_strings.dart';
import '../../models/enums.dart';
import '../../models/match_model.dart';
import '../../models/team.dart';
import '../../models/tournament.dart';
import '../../theme/app_theme.dart';
import '../../widgets/backgrounds.dart';
import '../../widgets/design_system.dart';
import '../../widgets/motion.dart';
import '../../widgets/share_cards/bracket_share_card.dart';
import '../../widgets/team_badge.dart';
import '../share/share_preview_screen.dart';

/// ترتيب أدوار الإقصاء (من الأقدم إلى النهائي)
const _bracketStageOrder = [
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

const double _cardWidth = 150;
const double _cardHeight = 118;
const double _baseGap = 14;

/// شاشة شجرة خروج المغلوب — تصميم "قوسين متقابلين" كلاسيكي (يمين/يسار)
/// يلتقيان عند الكأس في المنتصف، بنفس روح شجرة دوري أبطال أوروبا الرسمية،
/// لكن بألوان هوية eGaming. تتقدّم الفرق تلقائيًا لأن البيانات تُقرأ مباشرة
/// من نتائج المباريات الفعلية (الفصل 5.11 / 9.12).
class KnockoutBracketScreen extends StatelessWidget {
  const KnockoutBracketScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TournamentDetailProvider>();
    final tournament = provider.tournament;
    if (tournament == null) return const SizedBox.shrink();
    final color = AppTheme.colorFromHex(tournament.primaryColorHex);

    // كل جولة رقمية ضمن كل مرحلة تُعتبر عمودًا منفصلًا (ذهاب/إياب لنفس
    // الدور يُدمجان تحت نفس العمود لأن الفائز واحد لكل مواجهة)
    final columns = <_BracketColumn>[];
    for (final stage in _bracketStageOrder) {
      final stageMatches = provider.matches.where((m) => m.stage == stage && !m.isBye).toList();
      if (stageMatches.isEmpty) continue;
      final byPair = <String, List<MatchModel>>{};
      for (final m in stageMatches) {
        final key = ([m.homeTeamId, m.awayTeamId]..sort()).join('_');
        byPair.putIfAbsent(key, () => []).add(m);
      }
      final ties = byPair.values.map((legs) => _Tie(legs: legs..sort((a, b) => a.leg.compareTo(b.leg)))).toList();
      columns.add(_BracketColumn(stage: stage, ties: ties));
    }

    final hasFinal = columns.isNotEmpty && columns.last.stage == TournamentStage.final_;
    final finalTie = hasFinal ? columns.last.ties.first : null;
    final knockoutColumns = hasFinal ? columns.sublist(0, columns.length - 1) : columns;

    final champion = finalTie?.winnerTeamId == null ? null : provider.teamById(finalTie!.winnerTeamId!);

    return GameScaffold(
      appBar: AppBar(
        title: Text(context.tr('bracket_title_full')),
        backgroundColor: color,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: columns.isEmpty
          ? null
          : PressableScale(
              onTap: () => _openShareCard(context, tournament, provider),
              child: FloatingActionButton(
                heroTag: 'share_bracket',
                onPressed: () => _openShareCard(context, tournament, provider),
                child: const Icon(Icons.ios_share_rounded),
              ),
            ),
      body: columns.isEmpty
          ? Center(
              child: Text(context.tr('bracket_none_yet'), style: TextStyle(color: AppTheme.textMutedOnBg(context))),
            )
          : SingleChildScrollView(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.all(20),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // الجهة اليسرى: من الدور الأول (الأبعد) وصولًا لما قبل النهائي
                      for (int r = 0; r < knockoutColumns.length; r++) ...[
                        _RoundPanel(
                          column: knockoutColumns[r],
                          half: _Half.left,
                          roundDepth: r,
                          teamOf: provider.teamById,
                          accentColor: color,
                        ),
                        _BracketGutter(tieCount: _halfCount(knockoutColumns[r].ties.length), color: color),
                      ],
                      _CenterPiece(champion: champion, finalTie: finalTie, teamOf: provider.teamById, color: color),
                      // الجهة اليمنى: معكوسة (من الأقرب للنهائي إلى الدور الأول)
                      for (int r = knockoutColumns.length - 1; r >= 0; r--) ...[
                        _BracketGutter(tieCount: _halfCount(knockoutColumns[r].ties.length), color: color, mirrored: true),
                        _RoundPanel(
                          column: knockoutColumns[r],
                          half: _Half.right,
                          roundDepth: r,
                          teamOf: provider.teamById,
                          accentColor: color,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  void _openShareCard(BuildContext context, Tournament tournament, TournamentDetailProvider provider) {
    final knockoutMatches = provider.matches.where((m) => _bracketStageOrder.contains(m.stage)).toList();
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => SharePreviewScreen(
        fileName: 'eGaming_bracket',
        cardBuilder: () => BracketShareCard(
          tournamentName: tournament.name,
          tournamentLogoPath: tournament.logoAssetPath,
          primaryColorHex: tournament.primaryColorHex,
          knockoutMatches: knockoutMatches,
          teamOf: provider.teamById,
        ),
      ),
    ));
  }
}

int _halfCount(int total) => (total / 2).ceil();

enum _Half { left, right }

class _Tie {
  final List<MatchModel> legs;
  _Tie({required this.legs});

  MatchModel get last => legs.last;
  bool get isPlayed => legs.every((m) => m.status == MatchStatus.played);

  /// المتأهل: نعتمد على فائز آخر مباراة مسجَّلة لهذه المواجهة (نفس منطق
  /// محرّك التقدّم في match_progression_service.dart)
  String? get winnerTeamId => isPlayed ? last.winnerTeamId : null;

  int? aggScoreFor(String teamId) {
    if (!isPlayed) return null;
    int total = 0;
    for (final m in legs) {
      if (m.homeTeamId == teamId) total += m.homeGoals ?? 0;
      if (m.awayTeamId == teamId) total += m.awayGoals ?? 0;
    }
    return total;
  }
}

class _BracketColumn {
  final TournamentStage stage;
  final List<_Tie> ties;
  _BracketColumn({required this.stage, required this.ties});

  /// النصف الأول من المواجهات (الجهة اليسرى) — بما أن كل جولة لاحقة تُبنى
  /// من فوز المباراتين المتتاليتين، يبقى تقسيم "النصف الأول/الثاني" صحيحًا
  /// ومتّسقًا تلقائيًا عبر كل الأدوار (خاصية ذاتية التشابه لأي شجرة إقصاء).
  List<_Tie> leftHalf() => ties.sublist(0, _halfCount(ties.length));
  List<_Tie> rightHalf() => ties.sublist(_halfCount(ties.length));
}

class _RoundPanel extends StatelessWidget {
  final _BracketColumn column;
  final _Half half;
  final int roundDepth;
  final Team? Function(String) teamOf;
  final Color accentColor;

  const _RoundPanel({
    required this.column,
    required this.half,
    required this.roundDepth,
    required this.teamOf,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final ties = half == _Half.left ? column.leftHalf() : column.rightHalf();
    final gap = _baseGap * (1 << roundDepth.clamp(0, 6));

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(_stageLabel(context, column.stage),
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: accentColor)),
        const SizedBox(height: 10),
        for (int i = 0; i < ties.length; i++) ...[
          EntranceFade(
            delay: Duration(milliseconds: 50 * roundDepth + 20 * i),
            child: _TieCard(tie: ties[i], teamOf: teamOf, accentColor: accentColor),
          ),
          if (i < ties.length - 1) SizedBox(height: gap),
        ],
      ],
    );
  }
}

/// الممر الفاصل بين عمودين — يرسم وصلات "قوسية" (خط أفقي ← رأسي ← أفقي)
/// تحاكي شكل شجرة الإقصاء الكلاسيكية، بعدد وصلات يطابق عدد مواجهات الدور
/// التالي (الأصغر)، بنفس تصاعد التباعد المستخدم في الأعمدة المجاورة.
class _BracketGutter extends StatelessWidget {
  final int tieCount;
  final Color color;
  final bool mirrored;
  const _BracketGutter({required this.tieCount, required this.color, this.mirrored = false});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 26,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 22), // مطابقة لارتفاع عنوان الجولة أعلى الأعمدة
          for (int i = 0; i < tieCount; i++) ...[
            CustomPaint(
              size: const Size(26, _cardHeight),
              painter: _ElbowPainter(color: color, mirrored: mirrored),
            ),
            if (i < tieCount - 1) SizedBox(height: _baseGap * 2),
          ],
        ],
      ),
    );
  }
}

class _ElbowPainter extends CustomPainter {
  final Color color;
  final bool mirrored;
  _ElbowPainter({required this.color, required this.mirrored});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.55)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final quarter = size.height / 4;
    final startY = quarter;
    final endY = size.height - quarter;
    final midY = size.height / 2;
    final x0 = mirrored ? size.width : 0.0;
    final x1 = size.width / 2;
    final x2 = mirrored ? 0.0 : size.width;

    final path = Path()
      ..moveTo(x0, startY)
      ..lineTo(x1, startY)
      ..lineTo(x1, endY)
      ..moveTo(x0, endY)
      ..lineTo(x1, endY)
      ..moveTo(x1, startY)
      ..lineTo(x1, midY)
      ..lineTo(x2, midY);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _TieCard extends StatelessWidget {
  final _Tie tie;
  final Team? Function(String) teamOf;
  final Color accentColor;
  const _TieCard({required this.tie, required this.teamOf, required this.accentColor});

  @override
  Widget build(BuildContext context) {
    final home = teamOf(tie.last.homeTeamId);
    final away = teamOf(tie.last.awayTeamId);
    final winnerId = tie.winnerTeamId;
    final isTwoLegged = tie.legs.length > 1;

    return Container(
      width: _cardWidth,
      height: _cardHeight,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: AppTheme.cardDecoration(context, borderColor: accentColor, opacity: 0.45),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _StackedSide(
            team: home,
            isWinner: winnerId != null && winnerId == home?.id,
            score: tie.aggScoreFor(home?.id ?? ''),
          ),
          if (isTwoLegged)
            Text(context.tr('bracket_two_legs'), style: TextStyle(fontSize: 8, color: AppTheme.textMutedOnBg(context)))
          else
            Container(height: 1.2, width: 40, color: accentColor.withValues(alpha: 0.35)),
          _StackedSide(
            team: away,
            isWinner: winnerId != null && winnerId == away?.id,
            score: tie.aggScoreFor(away?.id ?? ''),
          ),
        ],
      ),
    );
  }
}

/// شعار الفريق فوق اسم اللاعب الذي يقوده — بالضبط كما في التصميم المرجعي
class _StackedSide extends StatelessWidget {
  final Team? team;
  final bool isWinner;
  final int? score;
  const _StackedSide({required this.team, required this.isWinner, required this.score});

  @override
  Widget build(BuildContext context) {
    if (team == null) {
      return Column(
        children: [
          const SizedBox(height: 30),
          Text('—', style: TextStyle(color: AppTheme.textMutedOnBg(context), fontSize: 11)),
        ],
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            TeamBadge(
              name: team!.name,
              colorHex: team!.colorHex,
              flagEmoji: team!.flagEmoji,
              shortCode: team!.shortCode,
              secondaryColorHex: team!.secondaryColorHex,
              size: 32,
            ),
            if (score != null)
              Positioned(
                bottom: -4,
                right: -10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(
                    color: isWinner ? AppTheme.accentGold : AppTheme.bgDarkest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('$score',
                      style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w900,
                          color: isWinner ? Colors.black : Colors.white)),
                ),
              ),
          ],
        ),
        const SizedBox(height: 5),
        Text(
          team!.playerNameSnapshot ?? team!.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: isWinner ? FontWeight.w900 : FontWeight.w600,
            color: isWinner ? AppTheme.accentGold : AppTheme.textOnBg(context),
          ),
        ),
      ],
    );
  }
}

/// الكأس في المنتصف + مباراة النهائي (إن بدأت) بنفس أسلوب الصورة المرجعية
class _CenterPiece extends StatelessWidget {
  final Team? champion;
  final _Tie? finalTie;
  final Team? Function(String) teamOf;
  final Color color;
  const _CenterPiece({required this.champion, required this.finalTie, required this.teamOf, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (finalTie != null) ...[
            Text(context.tr('bracket_final_label'), style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: color)),
            const SizedBox(height: 10),
            _TieCard(tie: finalTie!, teamOf: teamOf, accentColor: AppTheme.accentGold),
            const SizedBox(height: 24),
          ],
          PulseGlow(
            minScale: 0.97,
            maxScale: 1.05,
            child: GlowAvatarPlaceholder(
              size: 88,
              color: champion == null ? AppTheme.textMutedOnBg(context) : AppTheme.accentGold,
              child: Icon(Icons.emoji_events,
                  size: 44, color: champion == null ? AppTheme.textMutedOnBg(context) : AppTheme.accentGold),
            ),
          ),
          const SizedBox(height: 10),
          if (champion != null) ...[
            TeamBadge(
              name: champion!.name,
              colorHex: champion!.colorHex,
              flagEmoji: champion!.flagEmoji,
              shortCode: champion!.shortCode,
              secondaryColorHex: champion!.secondaryColorHex,
              size: 36,
            ),
            const SizedBox(height: 6),
            Text(champion!.playerNameSnapshot ?? champion!.name,
                style: const TextStyle(fontWeight: FontWeight.w900, color: AppTheme.accentGold, fontSize: 13)),
            Text(context.tr('bracket_champion_label'), style: const TextStyle(fontSize: 11, color: AppTheme.accentGold)),
          ] else
            Text(context.tr('bracket_champion_placeholder'), style: TextStyle(fontSize: 11, color: AppTheme.textMutedOnBg(context))),
        ],
      ),
    );
  }
}
