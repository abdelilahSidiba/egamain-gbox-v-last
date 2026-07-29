import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/tournament_detail_provider.dart';
import '../../l10n/app_strings.dart';
import '../../models/enums.dart';
import '../../services/swiss_league_generator.dart';
import '../../theme/app_theme.dart';
import '../../widgets/backgrounds.dart';
import 'knockout_bracket_screen.dart';
import 'matches_tab.dart';
import 'standings_tab.dart';
import 'statistics_tab.dart';
import 'tournament_home_tab.dart';

/// لوحة تحكم البطولة الكاملة — مركز التحكم الرئيسي أثناء البطولة (الفصل 9.1 / 9.4)
/// تبويبات: 🏠 الرئيسية | ⚽ المباريات | 📊 الترتيب | 📈 الإحصائيات | 🏆 الشجرة (إن وُجدت أدوار إقصائية)
class TournamentDashboardScreen extends StatelessWidget {
  final String tournamentId;
  const TournamentDashboardScreen({super.key, required this.tournamentId});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => TournamentDetailProvider(tournamentId)..load(),
      child: const _DashboardBody(),
    );
  }
}

class _DashboardBody extends StatelessWidget {
  const _DashboardBody();

  void _showFormatExplainer(BuildContext context, int teamCount) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('📖 نظام البطولة'),
        content: SingleChildScrollView(
          child: Text(SwissLeagueGenerator.describeFormat(teamCount), style: const TextStyle(height: 1.6)),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('حسنًا')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TournamentDetailProvider>();

    // مهم: نتحقق من tournament == null فقط (وليس isLoading) هنا. كل حفظ
    // نتيجة/تأجيل/إعادة ضبط يستدعي load() من جديد فيصبح isLoading=true
    // للحظة — لو استبدلنا شجرة DefaultTabController/TabBarView بالكامل في
    // كل مرة، يُعاد إنشاء TabController من الصفر ويرجع دائمًا إلى التبويب
    // الأول (الرئيسية)، وهذا كان السبب الحقيقي وراء "العودة للرئيسية بعد
    // إدخال نتيجة". بعد أول تحميل ناجح، تبقى الشجرة (وموضع التبويب الحالي)
    // كما هي أثناء أي إعادة تحميل لاحقة في الخلفية.
    if (provider.tournament == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final tournament = provider.tournament!;
    final color = AppTheme.colorFromHex(tournament.primaryColorHex);
    final hasKnockout = tournament.format != TournamentFormat.league;
    final isSwiss = tournament.format == TournamentFormat.swissThenKnockout;
    final tabCount = hasKnockout ? 5 : 4;

    return DefaultTabController(
      length: tabCount,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: color,
          foregroundColor: Colors.white,
          title: Text(tournament.name),
          actions: [
            if (isSwiss)
              IconButton(
                icon: const Icon(Icons.info_outline),
                tooltip: 'شرح نظام البطولة',
                onPressed: () => _showFormatExplainer(context, provider.teams.length),
              ),
          ],
          bottom: TabBar(
            isScrollable: true,
            indicatorColor: Colors.white,
            tabs: [
              Tab(icon: const Icon(Icons.home_outlined), text: context.tr('tab_home')),
              Tab(icon: const Icon(Icons.sports_soccer_outlined), text: context.tr('matches_title')),
              Tab(icon: const Icon(Icons.leaderboard_outlined), text: context.tr('standings_title')),
              Tab(icon: const Icon(Icons.bar_chart_outlined), text: context.tr('statistics_title')),
              if (hasKnockout) Tab(icon: const Icon(Icons.emoji_events_outlined), text: context.tr('bracket_title')),
            ],
          ),
        ),
        body: StadiumBackdrop(
          glowColor: color,
          child: TabBarView(
            children: [
              const TournamentHomeTab(),
              const MatchesTab(),
              const StandingsTab(),
              const StatisticsTab(),
              if (hasKnockout) const KnockoutBracketScreen(),
            ],
          ),
        ),
      ),
    );
  }
}
