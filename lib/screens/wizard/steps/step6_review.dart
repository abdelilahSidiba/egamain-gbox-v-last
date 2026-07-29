import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../../data/tournament_repository.dart';
import '../../../l10n/app_strings.dart';
import '../../../models/enums.dart';
import '../../../models/team.dart';
import '../../../models/tournament.dart';
import '../../../services/sound_service.dart';
import '../../../services/tournament_engine.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/design_system.dart';
import '../../../widgets/motion.dart';
import '../../../widgets/team_badge.dart';
import '../../tournament/tournament_dashboard_screen.dart';
import '../wizard_state.dart';

class Step6Review extends StatefulWidget {
  const Step6Review({super.key});

  @override
  State<Step6Review> createState() => _Step6ReviewState();
}

class _Step6ReviewState extends State<Step6Review> {
  bool _isCreating = false;

  Future<void> _createTournament(WizardState state) async {
    setState(() => _isCreating = true);
    try {
      final engine = TournamentEngine();
      const uuid = Uuid();
      final tournamentId = uuid.v4();

      // بناء الفرق مباشرة من فتحات القرعة المعتمدة (تحتفظ بلون كل فريق)
      final teams = <Team>[];
      int seed = 0;
      for (final slot in state.teamSlots) {
        teams.add(Team(
          id: 'team_${tournamentId}_$seed',
          tournamentId: tournamentId,
          name: slot.teamName,
          playerId: slot.playerId,
          playerNameSnapshot: slot.playerName,
          colorHex: slot.teamColorHex,
          flagEmoji: slot.flagEmoji,
          shortCode: slot.shortCode,
          secondaryColorHex: slot.secondaryColorHex,
          seed: seed,
        ));
        seed++;
      }

      final teamsPerPlayer = <String, int>{};
      for (final slot in state.teamSlots) {
        teamsPerPlayer[slot.playerId] = (teamsPerPlayer[slot.playerId] ?? 0) + 1;
      }
      final allowsMulti = teamsPerPlayer.values.any((c) => c > 1);

      final tournament = Tournament(
        id: tournamentId,
        name: state.name.trim(),
        type: state.selectedType!,
        format: Tournament.formatFor(state.selectedType!),
        logoAssetPath: state.logoImagePath,
        primaryColorHex: state.primaryColorHex,
        startDate: state.tournamentDate,
        notes: state.notes,
        status: TournamentStatus.ongoing,
        rules: state.rules,
        allowsMultiTeamPerPlayer: allowsMulti,
      );

      // التحقق النهائي من صحة البيانات قبل الحفظ (الفصل 5.3)
      engine.validate(
        tournamentName: tournament.name,
        assignments: _buildAssignments(state),
        requiredTeamCount: state.requiredTeamCount,
      );

      final matches = engine.generateInitialFixtures(tournament: tournament, teams: teams);

      await TournamentRepository().createFullTournament(
        tournament: tournament,
        teams: teams,
        matches: matches,
      );

      if (!mounted) return;
      SoundService.instance.success();
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => TournamentDashboardScreen(tournamentId: tournament.id),
        ),
      );
    } on TournamentValidationException catch (e) {
      _showError(e.message);
    } catch (e) {
      _showError(context.trp('step6_unexpected_error', [e]));
    } finally {
      if (mounted) setState(() => _isCreating = false);
    }
  }

  List<PlayerTeamAssignment> _buildAssignments(WizardState state) {
    final grouped = <String, List<String>>{};
    for (final slot in state.teamSlots) {
      grouped.putIfAbsent(slot.playerId, () => []).add(slot.teamName);
    }
    return state.selectedPlayers
        .where((p) => grouped.containsKey(p.id))
        .map((p) => PlayerTeamAssignment(p, grouped[p.id]!))
        .toList();
  }

  void _showError(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.tr('step6_create_failed_title')),
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(context.tr('step6_ok'))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WizardState>();
    final color = AppTheme.colorFromHex(state.primaryColorHex);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        EntranceFade(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color.withValues(alpha: 0.35), color.withValues(alpha: 0.08)],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
              borderRadius: BorderRadius.circular(AppTheme.radiusLg),
              border: Border.all(color: color, width: 1.4),
              boxShadow: [BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 16, spreadRadius: 1)],
            ),
            child: Row(
              children: [
                GlowAvatarPlaceholder(
                  size: 68,
                  color: color,
                  child: TeamBadge(
                    name: state.name,
                    colorHex: state.primaryColorHex,
                    photoPath: state.logoImagePath,
                    size: 60,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(state.name,
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppTheme.textOnBg(context))),
                      const SizedBox(height: 4),
                      StatusPill(
                        label: Tournament.defaultNameFor(state.selectedType!) == state.name
                            ? context.tr('step6_official_badge')
                            : context.tr('step6_custom_name_badge'),
                        color: color,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        EntranceFade(
          delay: const Duration(milliseconds: 60),
          child: GlowCard(
            borderColor: color,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Column(
              children: [
                InfoStatRow(icon: Icons.people_outline, label: context.tr('step6_players_count'), value: '${state.selectedPlayers.length}'),
                InfoStatRow(icon: Icons.shield_outlined, label: context.tr('step6_teams_count'), value: '${state.teamSlots.length}'),
                InfoStatRow(
                  icon: Icons.calendar_today_outlined,
                  label: context.tr('step6_date'),
                  value: state.tournamentDate != null
                      ? DateFormat('yyyy/MM/dd').format(state.tournamentDate!)
                      : context.tr('step6_not_set'),
                ),
                InfoStatRow(
                  icon: Icons.rule_outlined,
                  label: context.tr('step6_rules_level'),
                  value: switch (state.rulesLevel) {
                    RulesLevel.official => '🟢 ${context.tr('rules_level_official')}',
                    RulesLevel.modified => '🟡 ${context.tr('rules_level_modified')}',
                    RulesLevel.fullyCustom => '🔴 ${context.tr('rules_level_custom')}',
                  },
                  valueColor: AppTheme.accentGreen,
                ),
                if (state.notes != null && state.notes!.trim().isNotEmpty)
                  InfoStatRow(icon: Icons.notes_outlined, label: context.tr('step6_notes'), value: state.notes!),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Text(context.tr('step6_teams_section'),
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppTheme.accentGold)),
          ],
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            childAspectRatio: 2.6,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
          ),
          itemCount: state.teamSlots.length,
          itemBuilder: (context, index) {
            final slot = state.teamSlots[index];
            return EntranceFade(
              delay: Duration(milliseconds: 15 * index),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: AppTheme.cardDecoration(context, borderColor: AppTheme.accentBlue),
                child: Row(
                  children: [
                    TeamBadge(
                      name: slot.teamName,
                      colorHex: slot.teamColorHex,
                      flagEmoji: slot.flagEmoji,
                      shortCode: slot.shortCode,
                      secondaryColorHex: slot.secondaryColorHex,
                      size: 22,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text('${slot.teamName} (${slot.playerName})',
                          style: TextStyle(fontSize: 10.5, color: AppTheme.textOnBg(context)),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 28),
        GradientActionButton(
          label: _isCreating ? context.tr('step6_creating') : context.tr('step6_create_tournament'),
          icon: _isCreating ? null : Icons.emoji_events,
          gradient: LinearGradient(colors: [color, color.withValues(alpha: 0.7)]),
          textColor: Colors.white,
          onPressed: _isCreating ? null : () => _createTournament(state),
        ),
      ],
    );
  }
}


