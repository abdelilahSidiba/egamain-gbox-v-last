import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/rule_template_repository.dart';
import '../../../l10n/app_strings.dart';
import '../../../models/enums.dart';
import '../../../models/tournament.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/design_system.dart';
import '../../../widgets/motion.dart';
import '../wizard_state.dart';

String _tiebreakLabel(BuildContext context, TiebreakCriteria c) {
  switch (c) {
    case TiebreakCriteria.points:
      return context.tr('tiebreak_points');
    case TiebreakCriteria.headToHead:
      return context.tr('tiebreak_h2h');
    case TiebreakCriteria.goalDifference:
      return context.tr('tiebreak_gd');
    case TiebreakCriteria.goalsFor:
      return context.tr('tiebreak_gf');
    case TiebreakCriteria.goalsAgainstFewest:
      return context.tr('tiebreak_ga_fewest');
    case TiebreakCriteria.draw:
      return context.tr('tiebreak_draw');
  }
}

String _knockoutRuleLabel(BuildContext context, KnockoutTiebreakRule r) {
  switch (r) {
    case KnockoutTiebreakRule.directPenalties:
      return context.tr('knockout_direct_pens');
    case KnockoutTiebreakRule.extraTimeThenPenalties:
      return context.tr('knockout_et_pens');
    case KnockoutTiebreakRule.replayMatch:
      return context.tr('knockout_replay');
  }
}

class Step5Rules extends StatelessWidget {
  const Step5Rules({super.key});

  bool _hasKnockoutStage(TournamentFormat? format) =>
      format == TournamentFormat.cup ||
      format == TournamentFormat.groupsThenKnockout ||
      format == TournamentFormat.swissThenKnockout;

  bool _hasGroups(TournamentFormat? format) =>
      format == TournamentFormat.groupsThenKnockout ||
      format == TournamentFormat.swissThenKnockout;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WizardState>();
    final format = state.selectedType == null ? null : Tournament.formatFor(state.selectedType!);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        EntranceFade(child: _RulesLevelBanner(level: state.rulesLevel)),
        const SizedBox(height: 16),

        _SectionHeader(context.tr('step5_points_section')),
        GlowCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Column(
            children: [
              _PointsRow(
                label: context.tr('step5_win'),
                value: state.rules.pointsForWin,
                onChanged: (v) => state.updateRules(state.rules.copyWith(pointsForWin: v)),
              ),
              Divider(color: AppTheme.accentBlue.withValues(alpha: 0.12), height: 1),
              _PointsRow(
                label: context.tr('step5_draw'),
                value: state.rules.pointsForDraw,
                onChanged: (v) => state.updateRules(state.rules.copyWith(pointsForDraw: v)),
              ),
              Divider(color: AppTheme.accentBlue.withValues(alpha: 0.12), height: 1),
              _PointsRow(
                label: context.tr('step5_loss'),
                value: state.rules.pointsForLoss,
                onChanged: (v) => state.updateRules(state.rules.copyWith(pointsForLoss: v)),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),
        _SectionHeader(context.tr('step5_tiebreak_section')),
        GlowCard(padding: const EdgeInsets.symmetric(vertical: 4), child: _TiebreakReorderList(state: state)),

        const SizedBox(height: 20),
        SwitchListTile(
          title: Text(context.tr('step5_home_away')),
          subtitle: Text(context.tr('step5_home_away_sub')),
          value: state.rules.homeAndAway,
          onChanged: (v) => state.updateRules(state.rules.copyWith(homeAndAway: v)),
        ),

        if (_hasGroups(format)) ...[
          const SizedBox(height: 12),
          _SectionHeader(context.tr('step5_qualifiers_section')),
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.remove_circle_outline),
                onPressed: state.rules.qualifiersPerGroup > 1
                    ? () => state.updateRules(
                        state.rules.copyWith(qualifiersPerGroup: state.rules.qualifiersPerGroup - 1))
                    : null,
              ),
              Text('${state.rules.qualifiersPerGroup}', style: const TextStyle(fontSize: 16)),
              IconButton(
                icon: const Icon(Icons.add_circle_outline),
                onPressed: () => state.updateRules(
                    state.rules.copyWith(qualifiersPerGroup: state.rules.qualifiersPerGroup + 1)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(context.tr('step5_best_third_title')),
            subtitle: Text(context.tr('step5_best_third_sub')),
            value: state.rules.qualifyBestThirdPlaced,
            onChanged: (v) => state.updateRules(state.rules.copyWith(
              qualifyBestThirdPlaced: v,
              bestThirdPlacedCount: v && state.rules.bestThirdPlacedCount == 0 ? 4 : null,
            )),
          ),
          if (state.rules.qualifyBestThirdPlaced)
            Row(
              children: [
                Text(context.tr('step5_best_third_count')),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: state.rules.bestThirdPlacedCount > 1
                      ? () => state.updateRules(
                          state.rules.copyWith(bestThirdPlacedCount: state.rules.bestThirdPlacedCount - 1))
                      : null,
                ),
                Text('${state.rules.bestThirdPlacedCount}', style: const TextStyle(fontSize: 16)),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: () => state.updateRules(
                      state.rules.copyWith(bestThirdPlacedCount: state.rules.bestThirdPlacedCount + 1)),
                ),
              ],
            ),
        ],

        if (_hasKnockoutStage(format)) ...[
          const SizedBox(height: 12),
          _SectionHeader(context.tr('step5_knockout_tiebreak_section')),
          GlowCard(
            padding: EdgeInsets.zero,
            child: RadioGroup<KnockoutTiebreakRule>(
              groupValue: state.rules.knockoutTiebreak,
              onChanged: (v) {
                if (v != null) state.updateRules(state.rules.copyWith(knockoutTiebreak: v));
              },
              child: Column(
                children: KnockoutTiebreakRule.values
                    .map((rule) => RadioListTile<KnockoutTiebreakRule>(
                          value: rule,
                          title: Text(_knockoutRuleLabel(context, rule)),
                        ))
                    .toList(),
              ),
            ),
          ),
        ],

        const SizedBox(height: 24),
        OutlinePillButton(
          icon: Icons.save_outlined,
          label: context.tr('step5_save_template'),
          onPressed: () => _saveAsTemplate(context, state),
        ),
      ],
    );
  }

  Future<void> _saveAsTemplate(BuildContext context, WizardState state) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.tr('step5_save_template_title')),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(hintText: context.tr('step5_save_template_hint')),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(context.tr('action_cancel'))),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: Text(context.tr('action_save')),
          ),
        ],
      ),
    );
    if (name != null && name.isNotEmpty) {
      await RuleTemplateRepository().save(name, state.rules);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.trp('step5_template_saved', [name]))));
      }
    }
  }
}

class _RulesLevelBanner extends StatelessWidget {
  final RulesLevel level;
  const _RulesLevelBanner({required this.level});

  @override
  Widget build(BuildContext context) {
    late String emoji;
    late String label;
    late Color color;
    switch (level) {
      case RulesLevel.official:
        emoji = '🟢';
        label = context.tr('rules_level_official');
        color = Colors.green;
        break;
      case RulesLevel.modified:
        emoji = '🟡';
        label = context.tr('rules_level_modified');
        color = Colors.orange;
        break;
      case RulesLevel.fullyCustom:
        emoji = '🔴';
        label = context.tr('rules_level_custom');
        color = Colors.red;
        break;
    }
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: color),
        boxShadow: [BoxShadow(color: color.withValues(alpha: 0.25), blurRadius: 12, spreadRadius: 1)],
      ),
      child: Row(
        children: [
          Icon(Icons.shield_outlined, color: color, size: 22),
          const SizedBox(width: 10),
          Text(emoji, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 6),
          Expanded(
            child: Text(context.trp('rules_level_prefix', [label]),
                style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 14)),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String text;
  const _SectionHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppTheme.accentGold)),
    );
  }
}

class _PointsRow extends StatelessWidget {
  final String label;
  final int value;
  final ValueChanged<int> onChanged;
  const _PointsRow({required this.label, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(label, style: TextStyle(color: AppTheme.textOnBg(context)))),
          IconButton(
            icon: const Icon(Icons.remove_circle_outline, color: AppTheme.accentBlue),
            onPressed: value > 0 ? () => onChanged(value - 1) : null,
          ),
          SizedBox(
            width: 28,
            child: Text('$value',
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w800, color: AppTheme.accentGold, fontSize: 16)),
          ),
          IconButton(
            icon: const Icon(Icons.add_circle_outline, color: AppTheme.accentBlue),
            onPressed: () => onChanged(value + 1),
          ),
        ],
      ),
    );
  }
}

class _TiebreakReorderList extends StatelessWidget {
  final WizardState state;
  const _TiebreakReorderList({required this.state});

  @override
  Widget build(BuildContext context) {
    final order = state.rules.tiebreakOrder;
    return ReorderableListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: order.length,
      onReorder: (oldIndex, newIndex) {
        final newOrder = List<TiebreakCriteria>.from(order);
        if (newIndex > oldIndex) newIndex -= 1;
        final item = newOrder.removeAt(oldIndex);
        newOrder.insert(newIndex, item);
        state.updateRules(state.rules.copyWith(tiebreakOrder: newOrder));
      },
      itemBuilder: (context, index) {
        final criteria = order[index];
        return ListTile(
          key: ValueKey(criteria),
          leading: CircleAvatar(
            radius: 13,
            backgroundColor: AppTheme.accentBlue,
            child: Text('${index + 1}',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppTheme.textOnBg(context))),
          ),
          title: Text(_tiebreakLabel(context, criteria), style: TextStyle(color: AppTheme.textOnBg(context))),
          trailing: Icon(Icons.drag_handle, color: AppTheme.textMutedOnBg(context)),
        );
      },
    );
  }
}
