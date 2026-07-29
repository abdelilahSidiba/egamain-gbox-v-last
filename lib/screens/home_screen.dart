import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../screens/hall_of_fame/hall_of_fame_screen.dart';
import '../screens/players/players_list_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/tournament/tournaments_list_screen.dart';
import '../widgets/design_system.dart';

/// الشاشة الرئيسية للتطبيق — شريط تنقل سفلي مخصّص بين الأقسام الأربعة
/// الأساسية، بنفس نمط الصندوق المذهَّب حول العنصر النشط في التصميم المرجعي.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final _pages = const [
    TournamentsListScreen(),
    PlayersListScreen(),
    HallOfFameScreen(),
    SettingsScreen(),
  ];

  List<GameBottomNavItem> _items(BuildContext context) => [
        GameBottomNavItem(
            icon: Icons.emoji_events_outlined, selectedIcon: Icons.emoji_events, label: context.tr('nav_tournaments')),
        GameBottomNavItem(icon: Icons.groups_outlined, selectedIcon: Icons.groups, label: context.tr('nav_players')),
        GameBottomNavItem(
            icon: Icons.workspace_premium_outlined,
            selectedIcon: Icons.workspace_premium,
            label: context.tr('nav_hall_of_fame')),
        GameBottomNavItem(icon: Icons.settings_outlined, selectedIcon: Icons.settings, label: context.tr('nav_settings')),
      ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: GameBottomNavBar(
        items: _items(context),
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
      ),
    );
  }
}
