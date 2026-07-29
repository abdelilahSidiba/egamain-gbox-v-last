import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/official_tournament_data.dart';
import '../../../l10n/app_strings.dart';
import '../../../models/player.dart';
import '../../../services/sound_service.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/design_system.dart';
import '../../../widgets/motion.dart';
import '../../../widgets/team_badge.dart';
import '../wizard_state.dart';

class Step4TeamDistribution extends StatefulWidget {
  const Step4TeamDistribution({super.key});

  @override
  State<Step4TeamDistribution> createState() => _Step4TeamDistributionState();
}

class _Step4TeamDistributionState extends State<Step4TeamDistribution> {
  final _random = Random();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = context.read<WizardState>();
      if (state.teamSlots.isEmpty) {
        if (state.manualAssignmentMode) {
          _initEmptyManualSlots(state);
        } else {
          _draw(state);
        }
      }
    });
  }

  /// يبني قائمة أسماء الفرق المتاحة: من مكتبة التطبيق للبطولات الرسمية،
  /// أو أسماء افتراضية قابلة للتعديل يدويًا للبطولات المخصصة (الفصل 3.5)
  List<OfficialTeamData> _teamPool(WizardState state) {
    final playerCount = state.selectedPlayers.length;
    if (!state.isCustomType && state.selectedType != null) {
      final officialPool = OfficialTournamentData.teamsFor(state.selectedType!);
      if (officialPool.isNotEmpty) {
        if (officialPool.length >= playerCount) return officialPool;
        // احتياطي نادر: عدد اللاعبين أكبر من حجم المكتبة الرسمية — نُكمل
        // بأسماء عامة بدل تكرار منتخب/نادٍ حقيقي على أكثر من لاعب.
        final extra = List.generate(
          playerCount - officialPool.length,
          (i) => OfficialTeamData('فريق ${officialPool.length + i + 1}', '#1565C0'),
        );
        return [...officialPool, ...extra];
      }
    }
    final count = state.requiredTeamCount ?? playerCount;
    return List.generate(count, (i) => OfficialTeamData('فريق ${i + 1}', '#1565C0'));
  }

  /// إجراء القرعة العشوائية الكاملة (الفصل 3.9) — فريق واحد فريد لكل لاعب
  /// بدون أي تكرار للاسم الرسمي على أكثر من لاعب، وبدون أي لاعب يتحكم
  /// بأكثر من فريق واحد أبدًا.
  void _draw(WizardState state) {
    final players = List<Player>.from(state.selectedPlayers)..shuffle(_random);
    final pool = List<OfficialTeamData>.from(_teamPool(state))..shuffle(_random);

    final slots = <TeamSlot>[];
    for (int i = 0; i < players.length; i++) {
      final player = players[i];
      final teamData = pool[i];
      slots.add(TeamSlot(
        playerId: player.id,
        playerName: player.name,
        playerColorHex: player.colorHex,
        teamName: teamData.name,
        teamColorHex: teamData.colorHex,
        flagEmoji: teamData.flagEmoji,
        shortCode: teamData.shortCode,
        secondaryColorHex: teamData.secondaryColorHex,
      ));
    }
    state.setTeamSlots(slots);
  }

  /// يهيّئ فتحات فارغة (بدون فريق بعد) عند الدخول لأول مرة في الوضع اليدوي
  void _initEmptyManualSlots(WizardState state) {
    final slots = state.selectedPlayers
        .map((p) => TeamSlot(
              playerId: p.id,
              playerName: p.name,
              playerColorHex: p.colorHex,
              teamName: '',
              teamColorHex: '#455A64',
            ))
        .toList();
    state.setTeamSlots(slots);
  }

  void _switchMode(WizardState state, bool manual) {
    state.setAssignmentMode(manual);
    if (manual) {
      _initEmptyManualSlots(state);
    } else {
      _draw(state);
    }
  }

  Future<void> _manualPick(WizardState state, TeamSlot slot) async {
    final pool = _teamPool(state);
    final takenNames = state.teamSlots.map((s) => s.teamName).where((n) => n.isNotEmpty).toSet();

    final picked = await showModalBottomSheet<OfficialTeamData>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.isDark(context) ? AppTheme.surfaceDark : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        side: BorderSide(color: AppTheme.accentBlue, width: 1),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.75,
        minChildSize: 0.4,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.textMutedOnBg(context).withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Text(context.trp('step4_choose_team_for', [slot.playerName]),
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppTheme.textOnBg(context))),
            ),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                itemCount: pool.length,
                itemBuilder: (context, index) {
                  final team = pool[index];
                  final isTakenByOther = takenNames.contains(team.name) && team.name != slot.teamName;
                  return Opacity(
                    opacity: isTakenByOther ? 0.35 : 1,
                    child: ListTile(
                      enabled: !isTakenByOther,
                      leading: TeamBadge(
                        name: team.name,
                        colorHex: team.colorHex,
                        flagEmoji: team.flagEmoji,
                        shortCode: team.shortCode,
                        secondaryColorHex: team.secondaryColorHex,
                        size: 36,
                      ),
                      title: Text(team.name, style: TextStyle(color: AppTheme.textOnBg(context))),
                      trailing: isTakenByOther
                          ? Text(context.tr('step4_taken'), style: TextStyle(fontSize: 11, color: AppTheme.textMutedOnBg(context)))
                          : null,
                      onTap: isTakenByOther ? null : () => Navigator.of(context).pop(team),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );

    if (picked != null) {
      setState(() {
        slot.teamName = picked.name;
        slot.teamColorHex = picked.colorHex;
        slot.flagEmoji = picked.flagEmoji;
        slot.shortCode = picked.shortCode;
        slot.secondaryColorHex = picked.secondaryColorHex;
      });
      state.setTeamSlots(state.teamSlots);
    }
  }

  Future<void> _renameSlot(WizardState state, TeamSlot slot) async {
    final controller = TextEditingController(text: slot.teamName);
    final newName = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.tr('step4_rename_title')),
        content: TextField(controller: controller, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(context.tr('action_cancel'))),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: Text(context.tr('action_save')),
          ),
        ],
      ),
    );
    if (newName != null && newName.isNotEmpty) {
      setState(() => slot.teamName = newName);
      state.setTeamSlots(state.teamSlots); // لإشعار المستمعين بالتغيير
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WizardState>();
    final allAssigned = state.manualAssignmentMode
        ? state.teamSlots.every((s) => s.teamName.isNotEmpty)
        : true;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: _ModeToggle(
            manual: state.manualAssignmentMode,
            enabled: !state.drawConfirmed,
            onChanged: (manual) => _switchMode(state, manual),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              if (!state.manualAssignmentMode)
                Expanded(
                  child: OutlinePillButton(
                    label: context.tr('step4_redraw'),
                    icon: Icons.casino_outlined,
                    onPressed: state.drawConfirmed ? null : () => _draw(state),
                  ),
                ),
              if (!state.manualAssignmentMode) const SizedBox(width: 12),
              Expanded(
                child: GradientActionButton(
                  label: state.drawConfirmed ? context.tr('step4_confirmed') : context.tr('step4_confirm_draw'),
                  icon: state.drawConfirmed ? Icons.check_circle : Icons.check,
                  onPressed: (state.drawConfirmed || !allAssigned)
                      ? null
                      : () {
                          state.confirmDraw();
                          SoundService.instance.success();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(context.tr('step4_draw_complete'))),
                          );
                        },
                ),
              ),
            ],
          ),
        ),
        if (state.manualAssignmentMode && !allAssigned)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                context.tr('step4_manual_hint'),
                style: const TextStyle(fontSize: 11.5, color: AppTheme.accentGold),
              ),
            ),
          ),
        if (state.drawConfirmed)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                context.tr('step4_locked_hint'),
                style: TextStyle(fontSize: 11, color: AppTheme.textMutedOnBg(context)),
              ),
            ),
          ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: state.teamSlots.length,
            itemBuilder: (context, i) {
              final slot = state.teamSlots[i];
              return EntranceFade(
                delay: Duration(milliseconds: 25 * i),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: GlowCard(
                    onTap: (state.manualAssignmentMode && !state.drawConfirmed)
                        ? () => _manualPick(state, slot)
                        : null,
                    child: Row(
                      children: [
                        TeamBadge(
                          name: slot.playerName,
                          colorHex: slot.playerColorHex,
                          size: 34,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(slot.playerName,
                                  style: TextStyle(fontSize: 12, color: AppTheme.textMutedOnBg(context))),
                              const SizedBox(height: 2),
                              Text(
                                slot.teamName.isEmpty ? context.tr('step4_choose_team_placeholder') : slot.teamName,
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: slot.teamName.isEmpty ? AppTheme.accentGold : Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (slot.teamName.isNotEmpty)
                          TeamBadge(
                            name: slot.teamName,
                            colorHex: slot.teamColorHex,
                            flagEmoji: slot.flagEmoji,
                            shortCode: slot.shortCode,
                            secondaryColorHex: slot.secondaryColorHex,
                            size: 40,
                          ),
                        if (!state.drawConfirmed) ...[
                          const SizedBox(width: 6),
                          IconButton(
                            icon: Icon(
                              state.manualAssignmentMode ? Icons.edit_outlined : Icons.drive_file_rename_outline,
                              size: 20,
                              color: AppTheme.textMutedOnBg(context),
                            ),
                            onPressed: () => state.manualAssignmentMode
                                ? _manualPick(state, slot)
                                : _renameSlot(state, slot),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ModeToggle extends StatelessWidget {
  final bool manual;
  final bool enabled;
  final ValueChanged<bool> onChanged;
  const _ModeToggle({required this.manual, required this.enabled, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ModeButton(
            label: context.tr('step4_mode_random'),
            selected: !manual,
            onTap: enabled ? () => onChanged(false) : null,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ModeButton(
            label: context.tr('step4_mode_manual'),
            selected: manual,
            onTap: enabled ? () => onChanged(true) : null,
          ),
        ),
      ],
    );
  }
}

class _ModeButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  const _ModeButton({required this.label, required this.selected, this.onTap});

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap ?? () {},
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppTheme.accentBlue.withValues(alpha: 0.18) : Colors.transparent,
          borderRadius: BorderRadius.circular(AppTheme.radiusPill),
          border: Border.all(color: selected ? AppTheme.accentBlue : AppTheme.textMutedOnBg(context).withValues(alpha: 0.4)),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
            color: selected ? AppTheme.accentBlue : AppTheme.textMutedOnBg(context),
          ),
        ),
      ),
    );
  }
}
