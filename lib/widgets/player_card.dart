import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../models/player.dart';
import '../theme/app_theme.dart';
import 'design_system.dart';
import 'team_badge.dart';

/// بطاقة اللاعب داخل صفحة "اللاعبون" (الفصل 2.2)
class PlayerCard extends StatelessWidget {
  final Player player;
  final VoidCallback onTap;

  const PlayerCard({super.key, required this.player, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: GlowCard(
        borderColor: player.isLegend ? AppTheme.accentGold : AppTheme.accentBlue,
        onTap: onTap,
        child: Row(
          children: [
            TeamBadge(
              name: player.name,
              colorHex: player.colorHex,
              photoPath: player.photoPath,
              assetPath: player.logoAssetPath,
              size: 56,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          player.name,
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.textOnBg(context)),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (player.isLegend) ...[
                        const SizedBox(width: 6),
                        const Icon(Icons.star, color: AppTheme.accentGold, size: 18),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _StatChip(icon: '🏆', label: context.trp('card_tournaments_count', [player.tournamentsPlayed])),
                      _StatChip(icon: '🥇', label: context.trp('card_titles_count', [player.titlesWon])),
                      _StatChip(icon: '⚽', label: context.trp('card_matches_count', [player.matchesPlayed])),
                    ],
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_left, color: AppTheme.textMutedOnBg(context)),
          ],
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String icon;
  final String label;
  const _StatChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppTheme.isDark(context) ? AppTheme.surfaceDarkAlt : const Color(0xFFEFF2F8),
        borderRadius: BorderRadius.circular(AppTheme.radiusPill),
      ),
      child: Text('$icon $label', style: TextStyle(fontSize: 11.5, color: AppTheme.textMutedOnBg(context))),
    );
  }
}
