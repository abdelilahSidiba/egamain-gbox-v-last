import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'data/player_provider.dart';
import 'data/settings_provider.dart';
import 'l10n/app_strings.dart';
import 'screens/home_screen.dart';
import 'services/sound_navigator_observer.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const EGamingApp());
}

/// نقطة انطلاق تطبيق eGaming.
class EGamingApp extends StatelessWidget {
  const EGamingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PlayerProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()..load()),
        ChangeNotifierProvider(create: (_) => LocaleProvider()..load()),
      ],
      child: Consumer2<SettingsProvider, LocaleProvider>(
        builder: (context, settings, localeProvider, _) {
          return MaterialApp(
            title: 'eGaming',
            debugShowCheckedModeBanner: false,
            navigatorObservers: [SoundNavigatorObserver()],
            locale: localeProvider.locale,
            supportedLocales: const [Locale('ar'), Locale('en'), Locale('fr')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: settings.themeMode,
            home: const HomeScreen(),
          );
        },
      ),
    );
  }
}
