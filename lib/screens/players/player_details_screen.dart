import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../data/player_provider.dart';
import '../../data/player_repository.dart';
import '../../data/team_repository.dart';
import '../../data/tournament_repository.dart';
import '../../l10n/app_strings.dart';
import '../../models/enums.dart';
import '../../models/player.dart';
import '../../services/achievements_service.dart';
import '../../services/head_to_head_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/backgrounds.dart';
import '../../widgets/design_system.dart';
import '../../widgets/motion.dart';
import '../../widgets/team_badge.dart';
import 'add_edit_player_screen.dart';

/// عنصر سجل بطولة واحدة داخل صفحة اللاعب (الفصل 2.10)
class _TournamentHistoryItem {
  final String tournamentName;
  final String? tournamentLogo;
  final TournamentResult result;
  _TournamentHistoryItem(this.tournamentName, this.tournamentLogo, this.result);
}

class PlayerDetailsScreen extends StatefulWidget {
  final String playerId;
  const PlayerDetailsScreen({super.key, required this.playerId});

  @override
  State<PlayerDetailsScreen> createState() => _PlayerDetailsScreenState();
}

class _PlayerDetailsScreenState extends State<PlayerDetailsScreen> {
  final _playerRepo = PlayerRepository();
  final _teamRepo = TeamRepository();
  final _tournamentRepo = TournamentRepository();
  final _headToHeadService = HeadToHeadService();

  Player? _player;
  List<_TournamentHistoryItem> _history = [];
  List<RivalryRecord> _rivalries = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final player = await _playerRepo.getById(widget.playerId);
    final teams = await _teamRepo.getByPlayer(widget.playerId);

    final history = <_TournamentHistoryItem>[];
    for (final team in teams) {
      final tournament = await _tournamentRepo.getById(team.tournamentId);
      if (tournament == null) continue;

      TournamentResult result = TournamentResult.participant;
      if (tournament.championPlayerId == widget.playerId) {
        result = TournamentResult.champion;
      } else if (tournament.runnerUpPlayerId == widget.playerId) {
        result = TournamentResult.runnerUp;
      } else if (tournament.thirdPlacePlayerId == widget.playerId) {
        result = TournamentResult.thirdPlace;
      }

      history.add(_TournamentHistoryItem(tournament.name, tournament.logoAssetPath, result));
    }

    final rivalries = await _headToHeadService.getRivalries(widget.playerId);

    setState(() {
      _player = player;
      _history = history;
      _rivalries = rivalries;
      _loading = false;
    });
  }

  Future<void> _confirmDelete() async {
    final provider = context.read<PlayerProvider>();
    final active = await provider.isPlayerInActiveTournament(widget.playerId);

    if (active) {
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(context.tr('player_cannot_delete_title')),
          content: Text(context.tr('player_cannot_delete_message')),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(context.tr('step6_ok')),
            ),
          ],
        ),
      );
      return;
    }

    if (!mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.tr('player_delete_title')),
        content: Text(context.trp('player_delete_confirm', [_player?.name ?? ''])),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.tr('action_cancel')),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(context.tr('action_delete')),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await provider.deletePlayer(widget.playerId);
      if (mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final player = _player;
    if (player == null) {
      return Scaffold(body: Center(child: Text(context.tr('player_not_found'))));
    }

    return GameScaffold(
      appBar: AppBar(
        title: Text(player.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => AddEditPlayerScreen(existingPlayer: player),
                ),
              );
              _load();
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: _confirmDelete,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          EntranceFade(
            child: Center(
              child: Column(
                children: [
                  GlowAvatarPlaceholder(
                    size: 122,
                    color: player.isLegend ? AppTheme.accentGold : AppTheme.accentBlue,
                    child: TeamBadge(
                      name: player.name,
                      colorHex: player.colorHex,
                      photoPath: player.photoPath,
                      assetPath: player.logoAssetPath,
                      size: 108,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(player.name,
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppTheme.textOnBg(context))),
                  if (player.isLegend)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: StatusPill(label: context.tr('player_legend_badge'), color: AppTheme.accentGold),
                    ),
                  const SizedBox(height: 4),
                  Text(
                    context.trp('player_added_on', [DateFormat('yyyy/MM/dd').format(player.createdAt)]),
                    style: TextStyle(color: AppTheme.textMutedOnBg(context), fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          EntranceFade(delay: const Duration(milliseconds: 60), child: _StatsGrid(player: player)),
          const SizedBox(height: 24),
          EntranceFade(delay: const Duration(milliseconds: 100), child: _AchievementsSection(player: player)),
          const SizedBox(height: 24),
          if (_rivalries.isNotEmpty) ...[
            Text(context.tr('player_rivalries_section'),
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppTheme.accentGold)),
            const SizedBox(height: 8),
            ..._rivalries.map((r) => _RivalryCard(rivalry: r)),
            const SizedBox(height: 24),
          ],
          Text(context.tr('player_history_section'),
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppTheme.accentGold)),
          const SizedBox(height: 8),
          if (_history.isEmpty)
            Text(context.tr('player_no_tournaments_yet'),
                style: TextStyle(color: AppTheme.textMutedOnBg(context)))
          else
            ..._history.map((h) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: GlowCard(
                    child: Row(
                      children: [
                        TeamBadge(name: h.tournamentName, size: 40),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(h.tournamentName,
                              style: TextStyle(color: AppTheme.textOnBg(context), fontWeight: FontWeight.w700)),
                        ),
                        _ResultBadge(result: h.result),
                      ],
                    ),
                  ),
                )),
        ],
      ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  final Player player;
  const _StatsGrid({required this.player});

  @override
  Widget build(BuildContext context) {
    final stats = <(String, String)>[
      (context.tr('stat_tournaments'), '${player.tournamentsPlayed}'),
      (context.tr('stat_titles'), '${player.titlesWon}'),
      (context.tr('stat_runner_up'), '${player.runnerUpCount}'),
      (context.tr('stat_third_place'), '${player.thirdPlaceCount}'),
      (context.tr('stat_matches'), '${player.matchesPlayed}'),
      (context.tr('stat_wins'), '${player.wins}'),
      (context.tr('stat_draws'), '${player.draws}'),
      (context.tr('stat_losses'), '${player.losses}'),
      (context.tr('stat_goals_for'), '${player.goalsFor}'),
      (context.tr('stat_goals_against'), '${player.goalsAgainst}'),
      (context.tr('stat_goal_diff'), '${player.goalDifference}'),
      (context.tr('stat_win_rate'), '${player.winRate.toStringAsFixed(1)}%'),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 2.4,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: stats.length,
      itemBuilder: (context, index) {
        final (label, value) = stats[index];
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: AppTheme.cardDecoration(context, borderColor: AppTheme.accentBlue),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(value,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.accentGold)),
              Text(label, style: TextStyle(fontSize: 12, color: AppTheme.textMutedOnBg(context))),
            ],
          ),
        );
      },
    );
  }
}

class _AchievementsSection extends StatelessWidget {
  final Player player;
  const _AchievementsSection({required this.player});

  @override
  Widget build(BuildContext context) {
    final achievements = AchievementsService.computeFor(player);
    if (achievements.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.tr('player_achievements_section'),
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppTheme.accentGold)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: achievements
              .map((a) => StatusPill(label: '${a.emoji} ${a.label}', color: AppTheme.accentGold))
              .toList(),
        ),
      ],
    );
  }
}

class _RivalryCard extends StatelessWidget {
  final RivalryRecord rivalry;
  const _RivalryCard({required this.rivalry});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlowCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                TeamBadge(name: rivalry.rivalName, size: 32),
                const SizedBox(width: 8),
                Text(rivalry.rivalName, style: TextStyle(fontWeight: FontWeight.w800, color: AppTheme.textOnBg(context))),
                const Spacer(),
                Text('${rivalry.played} مباراة', style: TextStyle(color: AppTheme.textMutedOnBg(context), fontSize: 12)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _RivalryStat(label: context.tr('rivalry_win'), value: '${rivalry.wins}'),
                _RivalryStat(label: context.tr('rivalry_draw'), value: '${rivalry.draws}'),
                _RivalryStat(label: context.tr('rivalry_loss'), value: '${rivalry.losses}'),
                _RivalryStat(label: context.tr('rivalry_goals'), value: '${rivalry.goalsFor}-${rivalry.goalsAgainst}'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RivalryStat extends StatelessWidget {
  final String label;
  final String value;
  const _RivalryStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontWeight: FontWeight.w800, color: AppTheme.accentGold)),
        Text(label, style: TextStyle(fontSize: 11, color: AppTheme.textMutedOnBg(context))),
      ],
    );
  }
}

class _ResultBadge extends StatelessWidget {
  final TournamentResult result;
  const _ResultBadge({required this.result});

  @override
  Widget build(BuildContext context) {
    switch (result) {
      case TournamentResult.champion:
        return StatusPill(label: context.tr('result_champion'), color: AppTheme.accentGold);
      case TournamentResult.runnerUp:
        return StatusPill(label: context.tr('result_runner_up'), color: const Color(0xFFC0C0C0));
      case TournamentResult.thirdPlace:
        return StatusPill(label: context.tr('result_third_place'), color: const Color(0xFFCD7F32));
      case TournamentResult.participant:
        return StatusPill(label: context.tr('result_participant'), color: AppTheme.textMutedOnBg(context));
    }
  }
}
