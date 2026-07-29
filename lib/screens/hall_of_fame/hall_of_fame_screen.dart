import 'package:flutter/material.dart';
import '../../data/player_repository.dart';
import '../../l10n/app_strings.dart';
import '../../models/player.dart';
import '../../theme/app_theme.dart';
import '../../widgets/backgrounds.dart';
import '../../widgets/design_system.dart';
import '../../widgets/motion.dart';
import '../../widgets/team_badge.dart';
import '../players/player_details_screen.dart';

/// قاعة الشرف — "متحف" التطبيق، يعرض أفضل اللاعبين عبر التاريخ (الفصل 8.7 / 8.8)
class HallOfFameScreen extends StatefulWidget {
  const HallOfFameScreen({super.key});

  @override
  State<HallOfFameScreen> createState() => _HallOfFameScreenState();
}

class _HallOfFameScreenState extends State<HallOfFameScreen> {
  final _repository = PlayerRepository();
  List<Player> _players = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final all = await _repository.getAll();
    // ترتيب حسب عدد الألقاب، ثم نسبة الفوز عند التعادل (الفصل 8.8)
    all.sort((a, b) {
      final byTitles = b.titlesWon.compareTo(a.titlesWon);
      if (byTitles != 0) return byTitles;
      return b.winRate.compareTo(a.winRate);
    });
    setState(() {
      _players = all;
      _loading = false;
    });
  }

  String _medalFor(int index) {
    switch (index) {
      case 0:
        return '🥇';
      case 1:
        return '🥈';
      case 2:
        return '🥉';
      default:
        return '${index + 1}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return GameScaffold(
      appBar: AppBar(title: Text(context.tr('hof_title'))),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _players.isEmpty
              ? const _EmptyHallState()
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: _players.length,
                    itemBuilder: (context, index) {
                      final player = _players[index];
                      final isTopThree = index < 3;
                      return EntranceFade(
                        delay: Duration(milliseconds: 30 * index),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          child: GlowCard(
                            borderColor: isTopThree ? AppTheme.accentGold : AppTheme.accentBlue,
                            glow: isTopThree,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => PlayerDetailsScreen(playerId: player.id),
                              ),
                            ),
                            child: Row(
                              children: [
                                Text(_medalFor(index), style: const TextStyle(fontSize: 18)),
                                const SizedBox(width: 8),
                                TeamBadge(
                                  name: player.name,
                                  colorHex: player.colorHex,
                                  photoPath: player.photoPath,
                                  assetPath: player.logoAssetPath,
                                  size: 44,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Flexible(
                                            child: Text(
                                              player.name,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                  fontWeight: FontWeight.w800, color: AppTheme.textOnBg(context), fontSize: 15),
                                            ),
                                          ),
                                          if (player.isLegend) ...[
                                            const SizedBox(width: 4),
                                            const Icon(Icons.star, color: AppTheme.accentGold, size: 16),
                                          ],
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '🏆 ${player.titlesWon} لقب  •  ⚽ ${player.matchesPlayed} مباراة  •  '
                                        'فوز ${player.winRate.toStringAsFixed(0)}%',
                                        style: TextStyle(fontSize: 11.5, color: AppTheme.textMutedOnBg(context)),
                                      ),
                                    ],
                                  ),
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: List.generate(5, (i) {
                                    final filled = i < player.starRating.round();
                                    return Icon(
                                      filled ? Icons.star : Icons.star_border,
                                      size: 13,
                                      color: AppTheme.accentGold,
                                    );
                                  }),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}

class _EmptyHallState extends StatelessWidget {
  const _EmptyHallState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.workspace_premium, size: 64, color: AppTheme.accentGold),
            SizedBox(height: 12),
            Text('لا يوجد لاعبون بعد', style: TextStyle(color: AppTheme.textMutedOnBg(context))),
          ],
        ),
      ),
    );
  }
}
