import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/player_provider.dart';
import '../../l10n/app_strings.dart';
import '../../theme/app_theme.dart';
import '../../widgets/backgrounds.dart';
import '../../widgets/design_system.dart';
import '../../widgets/motion.dart';
import '../../widgets/player_card.dart';
import 'add_edit_player_screen.dart';
import 'player_details_screen.dart';

/// صفحة "اللاعبون" — قاعدة بيانات اللاعبين الخاصة بالمستخدم (الفصل 2.2)
class PlayersListScreen extends StatefulWidget {
  const PlayersListScreen({super.key});

  @override
  State<PlayersListScreen> createState() => _PlayersListScreenState();
}

class _PlayersListScreenState extends State<PlayersListScreen> {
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
    return GameScaffold(
      appBar: AppBar(title: Text(context.tr('players_title'))),
      floatingActionButton: PressableScale(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const AddEditPlayerScreen()),
        ),
        child: FloatingActionButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AddEditPlayerScreen()),
          ),
          child: const Icon(Icons.add),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: context.tr('players_search_hint'),
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          context.read<PlayerProvider>().search('');
                        },
                      ),
              ),
              onChanged: (value) => context.read<PlayerProvider>().search(value),
            ),
          ),
          Expanded(
            child: Consumer<PlayerProvider>(
              builder: (context, provider, _) {
                if (provider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (provider.players.isEmpty) {
                  return _EmptyPlayersState(
                    onCreate: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AddEditPlayerScreen()),
                    ),
                  );
                }
                return RefreshIndicator(
                  onRefresh: provider.loadPlayers,
                  child: ListView.builder(
                    padding: const EdgeInsets.only(bottom: 90, top: 4),
                    itemCount: provider.players.length,
                    itemBuilder: (context, index) {
                      final player = provider.players[index];
                      return EntranceFade(
                        delay: Duration(milliseconds: 30 * index),
                        child: PlayerCard(
                          player: player,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => PlayerDetailsScreen(playerId: player.id),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyPlayersState extends StatelessWidget {
  final VoidCallback onCreate;
  const _EmptyPlayersState({required this.onCreate});

  @override
  Widget build(BuildContext context) {
    return EmptyStateView(
      icon: Icons.groups,
      title: context.tr('players_empty_title'),
      subtitle: context.tr('players_empty_subtitle'),
      primaryLabel: context.tr('players_add'),
      onPrimary: onCreate,
      color: AppTheme.accentBlue,
    );
  }
}
