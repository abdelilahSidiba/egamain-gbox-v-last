import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../l10n/app_strings.dart';
import '../../../models/enums.dart';
import '../../../models/tournament.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/design_system.dart';
import '../../../widgets/motion.dart';
import '../wizard_state.dart';

const _nationTypes = [
  TournamentType.worldCup,
  TournamentType.africaCup,
  TournamentType.europeCup,
  TournamentType.copaAmerica,
];

const _clubTypes = [
  TournamentType.uclOldFormat,
  TournamentType.uclNewFormat,
  TournamentType.laLiga,
  TournamentType.premierLeague,
  TournamentType.serieA,
  TournamentType.bundesliga,
  TournamentType.ligue1,
];

const _customTypes = [
  TournamentType.customLeague,
  TournamentType.customCup,
  TournamentType.customGroupsKnockout,
];

String _typeNameKey(TournamentType type) => 'type_${type.name}';

String _typeDescriptionKey(TournamentType type) {
  switch (type) {
    case TournamentType.worldCup:
      return 'desc_groups_knockout_32';
    case TournamentType.africaCup:
      return 'desc_groups_knockout_24';
    case TournamentType.europeCup:
      return 'desc_groups_knockout_24';
    case TournamentType.copaAmerica:
      return 'desc_groups_knockout_16';
    case TournamentType.uclOldFormat:
      return 'desc_ucl_old';
    case TournamentType.uclNewFormat:
      return 'desc_ucl_new';
    case TournamentType.laLiga:
      return 'desc_league_20';
    case TournamentType.premierLeague:
      return 'desc_league_20';
    case TournamentType.serieA:
      return 'desc_league_20';
    case TournamentType.bundesliga:
      return 'desc_league_18';
    case TournamentType.ligue1:
      return 'desc_league_18';
    case TournamentType.customLeague:
      return 'desc_custom_league';
    case TournamentType.customCup:
      return 'desc_custom_cup';
    case TournamentType.customGroupsKnockout:
      return 'desc_custom_groups';
  }
}

/// 📝 ملاحظة مهمة: عدد الفرق الفعلي في أي بطولة رسمية = عدد اللاعبين الذين
/// تختارهم في الخطوة التالية (لا يوجد "ملء تلقائي" ولا لاعب يتحكم بأكثر من
/// فريق أبدًا). الرقم المعروض هنا هو فقط الحد الأقصى لحجم مكتبة الفرق/المنتخبات
/// المتاحة داخل هذا النوع من البطولات.
class Step1TypeSelection extends StatelessWidget {
  const Step1TypeSelection({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WizardState>();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _SectionTitle(context.tr('step1_section_nations')),
        ..._nationTypes.map((t) => _TypeCard(type: t, selected: state.selectedType == t)),
        const SizedBox(height: 12),
        _SectionTitle(context.tr('step1_section_clubs')),
        ..._clubTypes.map((t) => _TypeCard(type: t, selected: state.selectedType == t)),
        const SizedBox(height: 12),
        _SectionTitle(context.tr('step1_section_custom')),
        ..._customTypes.map((t) => _TypeCard(type: t, selected: state.selectedType == t)),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        text,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppTheme.accentGold),
      ),
    );
  }
}

/// بطاقة نوع البطولة — تعطي إحساسًا بصريًا قويًا وواضحًا عند الاختيار:
/// تغيير كامل للخلفية بلون البطولة + إطار مضيء + علامة ✓ + تكبير طفيف.
class _TypeCard extends StatelessWidget {
  final TournamentType type;
  final bool selected;
  const _TypeCard({required this.type, required this.selected});

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.colorFromHex(Tournament.defaultColorFor(type));
    final count = Tournament.officialTeamCount(type);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: PressableScale(
        onTap: () => context.read<WizardState>().selectType(type),
        child: AnimatedScale(
          scale: selected ? 1.02 : 1.0,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            decoration: BoxDecoration(
              color: selected ? color.withValues(alpha: 0.22) : (AppTheme.isDark(context) ? AppTheme.surfaceDark : Colors.white),
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(color: color, width: selected ? 2 : 1),
              boxShadow: selected
                  ? [BoxShadow(color: color.withValues(alpha: 0.55), blurRadius: 18, spreadRadius: 1.5)]
                  : null,
            ),
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(colors: [color, color.withValues(alpha: 0.6)]),
                    boxShadow: selected
                        ? [BoxShadow(color: color.withValues(alpha: 0.6), blurRadius: 10, spreadRadius: 1)]
                        : null,
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    selected ? Icons.check_rounded : Icons.emoji_events,
                    color: Colors.white,
                    size: selected ? 26 : 22,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr(_typeNameKey(type)),
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          color: selected ? Colors.white : null,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        context.tr(_typeDescriptionKey(type)),
                        style: TextStyle(fontSize: 11.5, color: AppTheme.textMutedOnBg(context)),
                      ),
                    ],
                  ),
                ),
                if (count != null) ...[
                  const SizedBox(width: 8),
                  Column(
                    children: [
                      Text('$count', style: TextStyle(fontWeight: FontWeight.w800, color: color, fontSize: 16)),
                      Text(context.tr('step1_max_label'), style: TextStyle(fontSize: 9.5, color: AppTheme.textMutedOnBg(context))),
                    ],
                  ),
                ],
                if (selected) ...[
                  const SizedBox(width: 10),
                  PulseGlow(
                    minScale: 0.95,
                    maxScale: 1.1,
                    duration: const Duration(milliseconds: 1200),
                    child: Icon(Icons.check_circle, color: color, size: 26),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
