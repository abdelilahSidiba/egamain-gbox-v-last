import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/player_provider.dart';
import '../../../l10n/app_strings.dart';
import '../../../models/enums.dart';
import '../../../services/swiss_league_generator.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/design_system.dart';
import '../../../widgets/motion.dart';
import '../../../widgets/team_badge.dart';
import '../../players/add_edit_player_screen.dart';
import '../wizard_state.dart';

class Step3Players extends StatefulWidget {
  const Step3Players({super.key});

  @override
  State<Step3Players> createState() => _Step3PlayersState();
}

class _Step3PlayersState extends State<Step3Players> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PlayerProvider>().loadPlayers();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wizardState = context.watch<WizardState>();
    final playerProvider = context.watch<PlayerProvider>();
    final required = wizardState.requiredTeamCount;
    final maxAvailable = wizardState.maxAvailableTeams;

    final filtered = playerProvider.players
        .where((p) => p.name.contains(_searchController.text.trim()))
        .toList();

    final allSelected = filtered.isNotEmpty && filtered.every((p) => wizardState.isPlayerSelected(p));

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  wizardState.isCustomType && required != null
                      ? context.trp('step3_selected_custom', [wizardState.selectedPlayers.length, required])
                      : context.trp('step3_selected_official', [wizardState.selectedPlayers.length]),
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppTheme.accentGold),
                ),
              ),
              TextButton.icon(
                onPressed: filtered.isEmpty ? null : () => wizardState.toggleSelectAll(filtered),
                icon: Icon(allSelected ? Icons.deselect : Icons.select_all, size: 18),
                label: Text(allSelected ? context.tr('step3_deselect_all') : context.tr('step3_select_all')),
              ),
              IconButton.filledTonal(
                icon: const Icon(Icons.person_add_alt_1),
                tooltip: context.tr('step3_add_player_tooltip'),
                onPressed: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const AddEditPlayerScreen()),
                  );
                  if (context.mounted) context.read<PlayerProvider>().loadPlayers();
                },
              ),
            ],
          ),
        ),
        if (wizardState.isCustomType && required != null && wizardState.selectedPlayers.length != required)
          _CustomProgressBanner(selectedCount: wizardState.selectedPlayers.length, required: required),
        if (!wizardState.isCustomType && maxAvailable != null && wizardState.selectedPlayers.length > maxAvailable)
          _OverLimitBanner(selectedCount: wizardState.selectedPlayers.length, max: maxAvailable),
        if (wizardState.selectedType == TournamentType.uclNewFormat)
          _SwissFormatBanner(selectedCount: wizardState.selectedPlayers.length),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: context.tr('step3_search_hint'),
              prefixIcon: const Icon(Icons.search),
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),
        Expanded(
          child: playerProvider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : filtered.isEmpty
                  ? Center(
                      child: Text(context.tr('step3_empty'), style: TextStyle(color: AppTheme.textMutedOnBg(context))))
                  : ListView.builder(
                      padding: const EdgeInsets.only(top: 8, bottom: 16),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final player = filtered[index];
                        final selected = wizardState.isPlayerSelected(player);
                        return EntranceFade(
                          delay: Duration(milliseconds: 20 * index),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                            child: GlowCard(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              borderColor: selected ? AppTheme.accentBlue : AppTheme.textMutedOnBg(context),
                              onTap: () => wizardState.togglePlayer(player),
                              child: Row(
                                children: [
                                  TeamBadge(
                                    name: player.name,
                                    colorHex: player.colorHex,
                                    photoPath: player.photoPath,
                                    assetPath: player.logoAssetPath,
                                    size: 40,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(player.name,
                                        style: TextStyle(color: AppTheme.textOnBg(context), fontWeight: FontWeight.w700)),
                                  ),
                                  Checkbox(value: selected, onChanged: (_) => wizardState.togglePlayer(player)),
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

/// تقدّم اختيار اللاعبين مقارنة بعدد الفرق المحدَّد للبطولة المخصصة (الفصل 3.5)
class _CustomProgressBanner extends StatelessWidget {
  final int selectedCount;
  final int required;
  const _CustomProgressBanner({required this.selectedCount, required this.required});

  @override
  Widget build(BuildContext context) {
    final remaining = required - selectedCount;
    final color = remaining > 0 ? AppTheme.accentBlue : AppTheme.accentRed;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              remaining > 0
                  ? context.trp('step3_progress_need_more', [remaining, required])
                  : context.trp('step3_progress_too_many', [-remaining, required]),
              style: TextStyle(fontSize: 12.5, color: AppTheme.textOnBg(context)),
            ),
          ),
        ],
      ),
    );
  }
}

/// إرشاد نظام "الدوري الموحد" (Swiss League) — يوضّح شرط العدد الزوجي بين
/// 16 و36، ويعرض ملخصًا حيًا لشكل البطولة بمجرد أن يصبح العدد صالحًا
/// (الفصل 5.11: ثامنًا - واجهة المستخدم)
class _SwissFormatBanner extends StatelessWidget {
  final int selectedCount;
  const _SwissFormatBanner({required this.selectedCount});

  @override
  Widget build(BuildContext context) {
    final valid = selectedCount >= 16 && selectedCount <= 36 && selectedCount.isEven;
    final color = valid ? AppTheme.accentGreen : AppTheme.accentGold;

    String message;
    if (selectedCount < 16) {
      message = context.trp('step3_swiss_need_more', [selectedCount]);
    } else if (selectedCount > 36) {
      message = context.trp('step3_swiss_too_many', [selectedCount]);
    } else if (selectedCount.isOdd) {
      message = context.trp('step3_swiss_odd', [selectedCount]);
    } else {
      final bigFormat = selectedCount >= 30;
      message = context.trp('step3_swiss_ready', [selectedCount, bigFormat ? 8 : 4, bigFormat ? 16 : 8]);
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Row(
        children: [
          Icon(valid ? Icons.check_circle_outline : Icons.info_outline, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(message, style: TextStyle(fontSize: 12.5, color: AppTheme.textOnBg(context))),
          ),
        ],
      ),
    );
  }
}

/// تحذير عند تجاوز عدد اللاعبين حجم مكتبة المنتخبات/الأندية الرسمية المتاحة
class _OverLimitBanner extends StatelessWidget {
  final int selectedCount;
  final int max;
  const _OverLimitBanner({required this.selectedCount, required this.max});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.accentRed.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: AppTheme.accentRed.withValues(alpha: 0.6)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppTheme.accentRed),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              context.trp('step3_over_limit', [selectedCount, max, selectedCount - max]),
              style: TextStyle(fontSize: 12.5, color: AppTheme.textOnBg(context)),
            ),
          ),
        ],
      ),
    );
  }
}
