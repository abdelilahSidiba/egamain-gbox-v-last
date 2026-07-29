import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/tournament_detail_provider.dart';
import '../../l10n/app_strings.dart';
import '../../models/enums.dart';
import '../../models/match_model.dart';
import '../../models/team.dart';
import '../../services/sound_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/design_system.dart';
import '../../widgets/motion.dart';
import '../../widgets/share_cards/matches_share_card.dart';
import '../../widgets/team_badge.dart';
import '../share/share_preview_screen.dart';
import 'match_result_dialog.dart';

/// تبويب المباريات — الأكثر استخدامًا داخل البطولة (الفصل 6 بالكامل)
class MatchesTab extends StatefulWidget {
  const MatchesTab({super.key});

  @override
  State<MatchesTab> createState() => _MatchesTabState();
}

class _MatchesTabState extends State<MatchesTab> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;


  int? _selectedRound;
  bool _quickEntryMode = false; // ⚡ الإدخال السريع (فكرة الفصل 6)
  bool _compactMode = false; // 🗜️ وضع مضغوط لعرض أكبر عدد من المباريات دفعة واحدة

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final provider = context.watch<TournamentDetailProvider>();
    final rounds = provider.availableRounds;
    if (rounds.isEmpty) {
      return Center(child: Text(context.tr('matches_none_yet'), style: TextStyle(color: AppTheme.textMutedOnBg(context))));
    }

    _selectedRound ??= rounds.first;
    if (!rounds.contains(_selectedRound)) _selectedRound = rounds.first;

    final roundMatches = provider.matchesForRound(_selectedRound!).where((m) => !m.isBye).toList();
    final finished = roundMatches.where((m) => m.status == MatchStatus.played).length;

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: PressableScale(
        onTap: () => _openShareCard(context, provider, _selectedRound!, roundMatches),
        child: FloatingActionButton(
          heroTag: 'share_matches',
          onPressed: () => _openShareCard(context, provider, _selectedRound!, roundMatches),
          child: const Icon(Icons.ios_share_rounded),
        ),
      ),
      body: Column(
        children: [
        _RoundSelector(
          currentRound: _selectedRound!,
          allRounds: rounds,
          onChanged: (r) => setState(() => _selectedRound = r),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  context.trp('matches_progress', [finished, roundMatches.length - finished]),
                  style: TextStyle(fontSize: 12.5, color: AppTheme.textMutedOnBg(context)),
                ),
              ),
              IconButton(
                icon: Icon(_compactMode ? Icons.view_agenda_outlined : Icons.view_compact_outlined),
                tooltip: _compactMode ? context.tr('matches_view_normal') : context.tr('matches_view_compact'),
                onPressed: () => setState(() => _compactMode = !_compactMode),
              ),
              if (!_compactMode)
                Row(
                  children: [
                    Text(context.tr('matches_quick_entry'), style: TextStyle(fontSize: 12, color: AppTheme.textMutedOnBg(context))),
                    Switch(
                      value: _quickEntryMode,
                      onChanged: (v) => setState(() => _quickEntryMode = v),
                    ),
                  ],
                ),
              IconButton(
                icon: const Icon(Icons.restart_alt),
                tooltip: context.tr('matches_reset_round_tooltip'),
                onPressed: () => _confirmResetRound(context, provider, _selectedRound!),
              ),
            ],
          ),
        ),
        Expanded(
          child: roundMatches.isEmpty
              ? Center(
                  child: Text(context.tr('matches_none_in_round'), style: TextStyle(color: AppTheme.textMutedOnBg(context))))
              : (_compactMode
                  ? ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      itemCount: roundMatches.length,
                      itemBuilder: (context, index) {
                        final match = roundMatches[index];
                        final home = provider.teamById(match.homeTeamId);
                        final away = provider.teamById(match.awayTeamId);
                        if (home == null || away == null) return const SizedBox.shrink();
                        return _CompactMatchCard(
                          match: match,
                          homeTeam: home,
                          awayTeam: away,
                          onTap: () => _MatchCard(match: match, homeTeam: home, awayTeam: away)._openResultSheet(context),
                        );
                      },
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: roundMatches.length,
                      itemBuilder: (context, index) {
                        final match = roundMatches[index];
                        final home = provider.teamById(match.homeTeamId);
                        final away = provider.teamById(match.awayTeamId);
                        if (home == null || away == null) return const SizedBox.shrink();

                        final card = _quickEntryMode
                            ? _QuickEntryMatchCard(match: match, homeTeam: home, awayTeam: away)
                            : _MatchCard(match: match, homeTeam: home, awayTeam: away);
                        return EntranceFade(delay: Duration(milliseconds: 25 * index), child: card);
                      },
                    )),
        ),
      ],
      ),
    );
  }

  void _openShareCard(
    BuildContext context,
    TournamentDetailProvider provider,
    int round,
    List<MatchModel> roundMatches,
  ) {
    final tournament = provider.tournament!;
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => SharePreviewScreen(
        fileName: 'eGaming_matches_round$round',
        cardBuilder: () => MatchesShareCard(
          tournamentName: tournament.name,
          tournamentLogoPath: tournament.logoAssetPath,
          primaryColorHex: tournament.primaryColorHex,
          round: round,
          matches: roundMatches,
          teamOf: provider.teamById,
        ),
      ),
    ));
  }

  Future<void> _confirmResetRound(
      BuildContext context, TournamentDetailProvider provider, int round) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.tr('matches_reset_round_tooltip')),
        content: Text(context.trp('matches_reset_round_confirm', [round])),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(context.tr('action_cancel'))),
          FilledButton.tonal(onPressed: () => Navigator.of(context).pop(true), child: Text(context.tr('action_confirm'))),
        ],
      ),
    );
    if (confirmed == true) await provider.resetRound(round);
  }
}

class _RoundSelector extends StatelessWidget {
  final int currentRound;
  final List<int> allRounds;
  final ValueChanged<int> onChanged;
  const _RoundSelector({required this.currentRound, required this.allRounds, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final index = allRounds.indexOf(currentRound);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: index > 0 ? () => onChanged(allRounds[index - 1]) : null,
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.accentBlue.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppTheme.radiusPill),
              border: Border.all(color: AppTheme.accentBlue.withValues(alpha: 0.4)),
            ),
            child: Text(context.trp('matches_round_label', [currentRound]),
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppTheme.textOnBg(context))),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: index < allRounds.length - 1 ? () => onChanged(allRounds[index + 1]) : null,
          ),
        ],
      ),
    );
  }
}

class _MatchCard extends StatelessWidget {
  final MatchModel match;
  final Team homeTeam;
  final Team awayTeam;
  const _MatchCard({required this.match, required this.homeTeam, required this.awayTeam});

  Color? _resultColor(BuildContext context, bool isHomeSide) {
    if (match.status != MatchStatus.played) return null;
    final winner = match.winnerTeamId;
    if (winner == null) return null; // تعادل حقيقي
    final isWinnerSide = isHomeSide ? winner == match.homeTeamId : winner == match.awayTeamId;
    return isWinnerSide ? AppTheme.accentGreen : null;
  }

  @override
  Widget build(BuildContext context) {
    final played = match.status == MatchStatus.played;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlowCard(
        borderColor: played ? AppTheme.accentGreen : AppTheme.accentBlue,
        onTap: () => _openResultSheet(context),
        onLongPress: () => _showLongPressMenu(context),
        child: Row(
          children: [
            Expanded(
              child: Column(
                children: [
                  TeamBadge(
                    name: homeTeam.name,
                    colorHex: homeTeam.colorHex,
                    flagEmoji: homeTeam.flagEmoji,
                    shortCode: homeTeam.shortCode,
                    secondaryColorHex: homeTeam.secondaryColorHex,
                    size: 36,
                  ),
                  const SizedBox(height: 4),
                  Text(homeTeam.playerNameSnapshot ?? '',
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: _resultColor(context, true) ?? AppTheme.textOnBg(context),
                          fontSize: 13),
                      overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            SizedBox(
              width: 90,
              child: Column(
                children: [
                  match.status == MatchStatus.played
                      ? Text(
                          '${match.homeGoals} - ${match.awayGoals}',
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppTheme.accentGold),
                        )
                      : const _VsBadge(),
                  if (match.hasPenalties)
                    Text('(${match.homePenalties}-${match.awayPenalties} ر.ت)',
                        style: TextStyle(fontSize: 11, color: AppTheme.textMutedOnBg(context))),
                  if (match.isPostponed)
                    Text(context.tr('matches_postponed'), style: const TextStyle(fontSize: 11, color: Colors.orange)),
                ],
              ),
            ),
            Expanded(
              child: Column(
                children: [
                  TeamBadge(
                    name: awayTeam.name,
                    colorHex: awayTeam.colorHex,
                    flagEmoji: awayTeam.flagEmoji,
                    shortCode: awayTeam.shortCode,
                    secondaryColorHex: awayTeam.secondaryColorHex,
                    size: 36,
                  ),
                  const SizedBox(height: 4),
                  Text(awayTeam.playerNameSnapshot ?? '',
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: _resultColor(context, false) ?? AppTheme.textOnBg(context),
                          fontSize: 13),
                      overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool get _isKnockout => match.stage != TournamentStage.leagueStage && match.stage != TournamentStage.groupStage;

  Future<void> _openResultSheet(BuildContext context) async {
    final provider = context.read<TournamentDetailProvider>();
    final rules = provider.tournament!.rules;
    final result = await showMatchResultSheet(
      context: context,
      match: match,
      homeTeam: homeTeam,
      awayTeam: awayTeam,
      isKnockoutStage: _isKnockout,
      rules: rules,
    );
    if (result != null) {
      await provider.saveResult(
        match: match,
        homeGoals: result.homeGoals,
        awayGoals: result.awayGoals,
        homePenalties: result.homePenalties,
        awayPenalties: result.awayPenalties,
        wentToExtraTime: result.wentToExtraTime,
      );
      SoundService.instance.success();
    }
  }

  void _showLongPressMenu(BuildContext context) {
    final provider = context.read<TournamentDetailProvider>();
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined, color: AppTheme.accentBlue),
              title: Text(context.tr('matches_edit_result')),
              onTap: () {
                Navigator.of(context).pop();
                _openResultSheet(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.push_pin_outlined, color: AppTheme.accentBlue),
              title: Text(context.tr('matches_postpone')),
              onTap: () async {
                Navigator.of(context).pop();
                await provider.postponeMatch(match);
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// شارة "VS" احترافية تُعرض بدل الشرطة عندما لم تُلعب المباراة بعد
class _VsBadge extends StatelessWidget {
  const _VsBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.accentBlue.withValues(alpha: 0.25), AppTheme.accentGold.withValues(alpha: 0.25)],
        ),
        borderRadius: BorderRadius.circular(AppTheme.radiusPill),
        border: Border.all(color: AppTheme.textMutedOnBg(context).withValues(alpha: 0.4)),
      ),
      child: Text(
        'VS',
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w900,
          fontStyle: FontStyle.italic,
          letterSpacing: 1,
          color: AppTheme.textOnBg(context),
        ),
      ),
    );
  }
}

/// بطاقة مضغوطة جدًا (فكرة "وضع اللقطة") — تتيح ظهور أكبر عدد من المباريات
/// في الشاشة دفعة واحدة، مناسبة لأخذ Screenshot يغطي جولة كاملة
class _CompactMatchCard extends StatelessWidget {
  final MatchModel match;
  final Team homeTeam;
  final Team awayTeam;
  final VoidCallback onTap;
  const _CompactMatchCard({
    required this.match,
    required this.homeTeam,
    required this.awayTeam,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final played = match.status == MatchStatus.played;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: AppTheme.isDark(context) ? AppTheme.surfaceDark : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: (played ? AppTheme.accentGreen : AppTheme.accentBlue).withValues(alpha: 0.25),
          ),
        ),
        child: Row(
          children: [
            TeamBadge(
              name: homeTeam.name,
              colorHex: homeTeam.colorHex,
              flagEmoji: homeTeam.flagEmoji,
              shortCode: homeTeam.shortCode,
              secondaryColorHex: homeTeam.secondaryColorHex,
              size: 22,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                homeTeam.playerNameSnapshot ?? '',
                style: TextStyle(fontSize: 11, color: AppTheme.textOnBg(context)),
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.right,
              ),
            ),
            SizedBox(
              width: 46,
              child: Center(
                child: Text(
                  played ? '${match.homeGoals}-${match.awayGoals}' : 'VS',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: played ? AppTheme.accentGold : AppTheme.textMutedOnBg(context),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Text(
                awayTeam.playerNameSnapshot ?? '',
                style: TextStyle(fontSize: 11, color: AppTheme.textOnBg(context)),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 6),
            TeamBadge(
              name: awayTeam.name,
              colorHex: awayTeam.colorHex,
              flagEmoji: awayTeam.flagEmoji,
              shortCode: awayTeam.shortCode,
              secondaryColorHex: awayTeam.secondaryColorHex,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}

/// بطاقة الإدخال السريع (⚡ فكرة الفصل 6) — حقلا إدخال مباشرين داخل البطاقة
class _QuickEntryMatchCard extends StatefulWidget {
  final MatchModel match;
  final Team homeTeam;
  final Team awayTeam;
  const _QuickEntryMatchCard({required this.match, required this.homeTeam, required this.awayTeam});

  @override
  State<_QuickEntryMatchCard> createState() => _QuickEntryMatchCardState();
}

class _QuickEntryMatchCardState extends State<_QuickEntryMatchCard> {
  late final TextEditingController _homeController;
  late final TextEditingController _awayController;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _homeController = TextEditingController(text: widget.match.homeGoals?.toString() ?? '');
    _awayController = TextEditingController(text: widget.match.awayGoals?.toString() ?? '');
  }

  @override
  void dispose() {
    _homeController.dispose();
    _awayController.dispose();
    super.dispose();
  }

  Future<void> _quickSave() async {
    if (_saving) return;
    final h = int.tryParse(_homeController.text);
    final a = int.tryParse(_awayController.text);
    if (h == null || a == null || h < 0 || a < 0) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.tr('matches_enter_valid_result'))));
      return;
    }
    setState(() => _saving = true);
    // ملاحظة: الإدخال السريع لا يدعم ركلات الترجيح — يُستخدم للجولات العادية
    // (الدوري/المجموعات)؛ للمباريات الإقصائية يُفضّل استخدام النافذة الكاملة.
    await context.read<TournamentDetailProvider>().saveResult(
          match: widget.match,
          homeGoals: h,
          awayGoals: a,
        );
    if (!mounted) return;
    setState(() => _saving = false);
    SoundService.instance.success();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.tr('matches_result_saved')), duration: const Duration(seconds: 1)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlowCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Text(widget.homeTeam.playerNameSnapshot ?? '',
                  overflow: TextOverflow.ellipsis, style: TextStyle(color: AppTheme.textOnBg(context))),
            ),
            SizedBox(
              width: 56,
              child: TextField(
                controller: _homeController,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                maxLength: 2,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                decoration: const InputDecoration(
                  isDense: true,
                  counterText: '',
                  contentPadding: EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                ),
              ),
            ),
            Padding(
                padding: EdgeInsets.symmetric(horizontal: 6),
                child: Text('-', style: TextStyle(color: AppTheme.textMutedOnBg(context)))),
            SizedBox(
              width: 56,
              child: TextField(
                controller: _awayController,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                maxLength: 2,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                decoration: const InputDecoration(
                  isDense: true,
                  counterText: '',
                  contentPadding: EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                ),
              ),
            ),
            Expanded(
              child: Text(widget.awayTeam.playerNameSnapshot ?? '',
                  overflow: TextOverflow.ellipsis, textAlign: TextAlign.left, style: TextStyle(color: AppTheme.textOnBg(context))),
            ),
            const SizedBox(width: 4),
            PressableScale(
              onTap: _saving ? () {} : _quickSave,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: AppTheme.accentGreen.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                  border: Border.all(color: AppTheme.accentGreen.withValues(alpha: 0.6)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _saving
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.accentGreen),
                          )
                        : const Icon(Icons.check_circle_outline, color: AppTheme.accentGreen, size: 18),
                    const SizedBox(width: 4),
                    Text(context.tr('action_save'),
                        style: const TextStyle(color: AppTheme.accentGreen, fontWeight: FontWeight.w800, fontSize: 12)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
