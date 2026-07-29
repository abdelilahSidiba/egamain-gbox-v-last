import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// يدير لغة التطبيق الحالية (عربي/إنجليزي/فرنسي) ويحفظ اختيار المستخدم
/// محليًا. اللغة العربية تبقى من اليمين لليسار تلقائيًا عبر Flutter نفسها
/// (Directionality تُشتق من اللغة المُختارة).
class LocaleProvider extends ChangeNotifier {
  static const _key = 'app_locale';

  Locale locale = const Locale('ar');

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_key);
    if (code != null) locale = Locale(code);
    notifyListeners();
  }

  Future<void> setLocale(Locale newLocale) async {
    locale = newLocale;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, newLocale.languageCode);
  }
}

/// نظام ترجمة مبسّط (بدون توليد كود) لتفادي أي فشل بناء غير قابل للتحقق منه
/// محليًا. يغطي حاليًا العناصر الأكثر ظهورًا في التطبيق (التنقّل الرئيسي،
/// الإعدادات، معالج الإنشاء، الحالات الفارغة)، وسيُستكمل تدريجيًا لبقية
/// الشاشات. الاستخدام: `context.tr('nav_tournaments')`.
class AppStrings {
  AppStrings._();

  static const Map<String, Map<String, String>> _values = {
    // ------- التنقّل الرئيسي -------
    'nav_tournaments': {'ar': 'البطولات', 'en': 'Tournaments', 'fr': 'Tournois'},
    'nav_players': {'ar': 'اللاعبون', 'en': 'Players', 'fr': 'Joueurs'},
    'nav_hall_of_fame': {'ar': 'قاعة الشرف', 'en': 'Hall of Fame', 'fr': "Panthéon"},
    'nav_settings': {'ar': 'الإعدادات', 'en': 'Settings', 'fr': 'Paramètres'},

    // ------- عام -------
    'action_cancel': {'ar': 'إلغاء', 'en': 'Cancel', 'fr': 'Annuler'},
    'action_save': {'ar': 'حفظ', 'en': 'Save', 'fr': 'Enregistrer'},
    'action_confirm': {'ar': 'تأكيد', 'en': 'Confirm', 'fr': 'Confirmer'},
    'action_next': {'ar': 'التالي', 'en': 'Next', 'fr': 'Suivant'},
    'action_back': {'ar': 'السابق', 'en': 'Back', 'fr': 'Précédent'},
    'action_create': {'ar': 'إنشاء', 'en': 'Create', 'fr': 'Créer'},
    'action_edit': {'ar': 'تعديل', 'en': 'Edit', 'fr': 'Modifier'},
    'action_delete': {'ar': 'حذف', 'en': 'Delete', 'fr': 'Supprimer'},
    'action_share': {'ar': 'مشاركة', 'en': 'Share', 'fr': 'Partager'},

    // ------- صفحة البطولات -------
    'tournaments_title': {'ar': '🏆 البطولات', 'en': '🏆 Tournaments', 'fr': '🏆 Tournois'},
    'tournaments_tab_active': {'ar': 'الجارية', 'en': 'Active', 'fr': 'En cours'},
    'tournaments_tab_archive': {'ar': '🏛️ الأرشيف', 'en': '🏛️ Archive', 'fr': '🏛️ Archives'},
    'tournaments_empty_title': {
      'ar': 'لا توجد بطولات جارية بعد',
      'en': 'No active tournaments yet',
      'fr': "Aucun tournoi en cours",
    },
    'tournaments_empty_subtitle': {
      'ar': 'أنشئ أول بطولة لك خلال أقل من دقيقة',
      'en': 'Create your first tournament in under a minute',
      'fr': 'Créez votre premier tournoi en moins d\'une minute',
    },
    'tournaments_create': {'ar': 'إنشاء بطولة', 'en': 'Create Tournament', 'fr': 'Créer un tournoi'},

    // ------- صفحة اللاعبين -------
    'players_title': {'ar': '👥 اللاعبون', 'en': '👥 Players', 'fr': '👥 Joueurs'},
    'players_search_hint': {'ar': 'ابحث عن لاعب...', 'en': 'Search for a player...', 'fr': 'Rechercher un joueur...'},
    'players_empty_title': {'ar': 'لا يوجد لاعبون بعد', 'en': 'No players yet', 'fr': 'Aucun joueur pour le moment'},
    'players_empty_subtitle': {
      'ar': 'أضِف أول لاعب قبل إنشاء أي بطولة',
      'en': 'Add your first player before creating a tournament',
      'fr': "Ajoutez votre premier joueur avant de créer un tournoi",
    },
    'players_add': {'ar': 'إضافة لاعب', 'en': 'Add Player', 'fr': 'Ajouter un joueur'},

    // ------- قاعة الشرف -------
    'hof_title': {'ar': '👑 قاعة الشرف', 'en': '👑 Hall of Fame', 'fr': '👑 Panthéon'},

    // ------- الإعدادات -------
    'settings_title': {'ar': '⚙️ الإعدادات', 'en': '⚙️ Settings', 'fr': '⚙️ Paramètres'},
    'settings_appearance': {'ar': 'المظهر', 'en': 'Appearance', 'fr': 'Apparence'},
    'settings_language': {'ar': 'اللغة', 'en': 'Language', 'fr': 'Langue'},
    'settings_theme_light': {'ar': '☀️ الوضع الفاتح', 'en': '☀️ Light Mode', 'fr': '☀️ Mode clair'},
    'settings_theme_dark': {'ar': '🌙 الوضع الداكن', 'en': '🌙 Dark Mode', 'fr': '🌙 Mode sombre'},
    'settings_theme_system': {'ar': '⚙️ حسب إعدادات الهاتف', 'en': '⚙️ System Default', 'fr': "⚙️ Système"},
    'settings_sound_section': {'ar': 'الأصوات والاهتزاز', 'en': 'Sound & Vibration', 'fr': 'Son et vibration'},
    'settings_sound': {'ar': '🔊 الأصوات', 'en': '🔊 Sound Effects', 'fr': '🔊 Effets sonores'},
    'settings_vibration': {'ar': '📳 الاهتزاز', 'en': '📳 Vibration', 'fr': '📳 Vibration'},
    'settings_intro_screen': {
      'ar': '🎬 شاشة تقديم البطولة',
      'en': '🎬 Tournament Intro Screen',
      'fr': "🎬 Écran d'introduction du tournoi",
    },
    'settings_backup_section': {
      'ar': 'النسخ الاحتياطي وإدارة البيانات',
      'en': 'Backup & Data Management',
      'fr': 'Sauvegarde et gestion des données',
    },
    'settings_backup_create': {'ar': '💾 إنشاء نسخة احتياطية', 'en': '💾 Create Backup', 'fr': '💾 Créer une sauvegarde'},
    'settings_backup_restore': {'ar': '📂 استعادة نسخة احتياطية', 'en': '📂 Restore Backup', 'fr': '📂 Restaurer une sauvegarde'},
    'settings_danger_zone': {'ar': 'منطقة الخطر', 'en': 'Danger Zone', 'fr': 'Zone de danger'},
    'settings_reset_app': {'ar': '🗑 إعادة ضبط التطبيق', 'en': '🗑 Reset App', 'fr': "🗑 Réinitialiser l'application"},
    'settings_about': {'ar': 'حول التطبيق', 'en': 'About', 'fr': 'À propos'},

    // ------- معالج إنشاء البطولة -------
    'wizard_title': {'ar': 'إنشاء بطولة', 'en': 'Create Tournament', 'fr': 'Créer un tournoi'},
    'wizard_step_type': {'ar': 'اختيار البطولة', 'en': 'Tournament Type', 'fr': 'Type de tournoi'},
    'wizard_step_info': {'ar': 'المعلومات', 'en': 'Info', 'fr': 'Infos'},
    'wizard_step_players': {'ar': 'اللاعبون', 'en': 'Players', 'fr': 'Joueurs'},
    'wizard_step_teams': {'ar': 'توزيع الفرق', 'en': 'Team Draw', 'fr': 'Tirage des équipes'},
    'wizard_step_rules': {'ar': 'القوانين', 'en': 'Rules', 'fr': 'Règles'},
    'wizard_step_review': {'ar': 'المراجعة', 'en': 'Review', 'fr': 'Résumé'},

    // ------- المباريات -------
    'tab_home': {'ar': 'الرئيسية', 'en': 'Home', 'fr': 'Accueil'},
    'matches_title': {'ar': 'المباريات', 'en': 'Matches', 'fr': 'Matchs'},
    'standings_title': {'ar': 'الترتيب', 'en': 'Standings', 'fr': 'Classement'},
    'statistics_title': {'ar': 'الإحصائيات', 'en': 'Statistics', 'fr': 'Statistiques'},
    'bracket_title': {'ar': 'الشجرة', 'en': 'Bracket', 'fr': 'Tableau'},

    // ------- الخطوة 1: اختيار نوع البطولة -------
    'step1_section_nations': {'ar': '🌍 بطولات المنتخبات', 'en': '🌍 National Team Tournaments', 'fr': '🌍 Tournois de sélections'},
    'step1_section_clubs': {'ar': '🏆 بطولات الأندية', 'en': '🏆 Club Tournaments', 'fr': '🏆 Tournois de clubs'},
    'step1_section_custom': {'ar': '⚽ بطولات مخصصة', 'en': '⚽ Custom Tournaments', 'fr': '⚽ Tournois personnalisés'},
    'step1_max_label': {'ar': 'حد أقصى', 'en': 'max', 'fr': 'max'},
    'type_worldCup': {'ar': 'كأس العالم', 'en': 'World Cup', 'fr': 'Coupe du monde'},
    'type_africaCup': {'ar': 'كأس أمم أفريقيا', 'en': 'Africa Cup of Nations', 'fr': "Coupe d'Afrique des Nations"},
    'type_europeCup': {'ar': 'كأس أمم أوروبا', 'en': 'European Championship', 'fr': "Championnat d'Europe"},
    'type_copaAmerica': {'ar': 'كوبا أمريكا', 'en': 'Copa América', 'fr': 'Copa América'},
    'type_uclOldFormat': {'ar': 'دوري أبطال أوروبا (النظام القديم)', 'en': 'Champions League (Old Format)', 'fr': 'Ligue des champions (ancien format)'},
    'type_uclNewFormat': {'ar': 'دوري أبطال أوروبا (النظام الجديد)', 'en': 'Champions League (New Format)', 'fr': 'Ligue des champions (nouveau format)'},
    'type_laLiga': {'ar': 'الدوري الإسباني', 'en': 'La Liga', 'fr': 'La Liga'},
    'type_premierLeague': {'ar': 'الدوري الإنجليزي', 'en': 'Premier League', 'fr': 'Premier League'},
    'type_serieA': {'ar': 'الدوري الإيطالي', 'en': 'Serie A', 'fr': 'Serie A'},
    'type_bundesliga': {'ar': 'الدوري الألماني', 'en': 'Bundesliga', 'fr': 'Bundesliga'},
    'type_ligue1': {'ar': 'الدوري الفرنسي', 'en': 'Ligue 1', 'fr': 'Ligue 1'},
    'type_customLeague': {'ar': 'دوري مخصص', 'en': 'Custom League', 'fr': 'Ligue personnalisée'},
    'type_customCup': {'ar': 'كأس مخصصة', 'en': 'Custom Cup', 'fr': 'Coupe personnalisée'},
    'type_customGroupsKnockout': {'ar': 'مجموعات + خروج مغلوب', 'en': 'Groups + Knockout', 'fr': 'Groupes + élimination directe'},
    'desc_groups_knockout_32': {'ar': 'مجموعات ثم خروج مغلوب — حتى 32 منتخبًا', 'en': 'Groups then knockout — up to 32 nations', 'fr': "Groupes puis élimination directe — jusqu'à 32 sélections"},
    'desc_groups_knockout_24': {'ar': 'مجموعات ثم خروج مغلوب — حتى 24 منتخبًا', 'en': 'Groups then knockout — up to 24 nations', 'fr': "Groupes puis élimination directe — jusqu'à 24 sélections"},
    'desc_groups_knockout_16': {'ar': 'مجموعات ثم خروج مغلوب — حتى 16 منتخبًا', 'en': 'Groups then knockout — up to 16 nations', 'fr': "Groupes puis élimination directe — jusqu'à 16 sélections"},
    'desc_ucl_old': {'ar': 'مجموعات + ذهاب وإياب — حتى 32 ناديًا', 'en': 'Groups + home/away — up to 32 clubs', 'fr': "Groupes + aller-retour — jusqu'à 32 clubs"},
    'desc_ucl_new': {'ar': 'دوري موحد (Swiss) — 16 إلى 36 ناديًا', 'en': 'Swiss league — 16 to 36 clubs', 'fr': 'Ligue suisse — 16 à 36 clubs'},
    'desc_league_20': {'ar': 'دوري ذهاب وإياب — حتى 20 ناديًا', 'en': 'Home/away league — up to 20 clubs', 'fr': "Championnat aller-retour — jusqu'à 20 clubs"},
    'desc_league_18': {'ar': 'دوري ذهاب وإياب — حتى 18 ناديًا', 'en': 'Home/away league — up to 18 clubs', 'fr': "Championnat aller-retour — jusqu'à 18 clubs"},
    'desc_custom_league': {'ar': 'دوري بعدد فرق تحدده أنت', 'en': 'A league with a team count you choose', 'fr': "Un championnat avec un nombre d'équipes au choix"},
    'desc_custom_cup': {'ar': 'خروج مغلوب مباشر بعدد فرق تحدده أنت', 'en': 'Direct knockout with a team count you choose', 'fr': "Élimination directe avec un nombre d'équipes au choix"},
    'desc_custom_groups': {'ar': 'مجموعات ثم خروج مغلوب بعدد فرق تحدده أنت', 'en': 'Groups then knockout with a team count you choose', 'fr': "Groupes puis élimination directe, nombre d'équipes au choix"},

    // ------- الخطوة 2: المعلومات -------
    'step2_logo_library': {'ar': 'اختيار شعار من مكتبة التطبيق', 'en': 'Choose a logo from the app library', 'fr': "Choisir un logo depuis la bibliothèque"},
    'step2_logo_gallery': {'ar': 'صورة من المعرض', 'en': 'Photo from gallery', 'fr': 'Photo depuis la galerie'},
    'step2_logo_camera': {'ar': 'التقاط صورة', 'en': 'Take a photo', 'fr': 'Prendre une photo'},
    'step2_logo_reset': {'ar': 'إزالة الصورة (الرجوع للشعار الافتراضي)', 'en': 'Remove photo (use default logo)', 'fr': "Supprimer la photo (logo par défaut)"},
    'step2_logo_hint': {'ar': 'اضغط على الشعار لتغييره', 'en': 'Tap the logo to change it', 'fr': 'Touchez le logo pour le modifier'},
    'step2_name_label': {'ar': 'اسم البطولة *', 'en': 'Tournament name *', 'fr': 'Nom du tournoi *'},
    'step2_date_label': {'ar': 'تاريخ البطولة (اختياري)', 'en': 'Tournament date (optional)', 'fr': 'Date du tournoi (facultatif)'},
    'step2_notes_label': {'ar': 'ملاحظات البطولة (اختياري)', 'en': 'Tournament notes (optional)', 'fr': 'Notes du tournoi (facultatif)'},
    'step2_notes_hint': {'ar': 'مثلاً: نهائي البطولة يوم الجمعة', 'en': 'e.g. Final is on Friday', 'fr': 'ex. : La finale a lieu vendredi'},
    'step2_team_count_label': {'ar': '👥 عدد الفرق المشاركة', 'en': '👥 Number of teams', 'fr': "👥 Nombre d'équipes"},
    'step2_team_count_hint': {
      'ar': 'ستحتاج لاحقًا إلى اختيار نفس هذا العدد بالضبط من اللاعبين — فريق واحد لكل لاعب.',
      'en': "You'll need to select exactly this many players later — one team per player.",
      'fr': "Vous devrez sélectionner exactement ce nombre de joueurs plus tard — une équipe par joueur.",
    },
    'step2_color_label': {'ar': '🎨 لون البطولة', 'en': '🎨 Tournament color', 'fr': '🎨 Couleur du tournoi'},

    // ------- الخطوة 3: اللاعبون -------
    'step3_selected_custom': {
      'ar': 'تم اختيار {0} / {1} لاعبًا',
      'en': '{0} / {1} players selected',
      'fr': '{0} / {1} joueurs sélectionnés',
    },
    'step3_selected_official': {
      'ar': 'تم اختيار {0} لاعبًا — فريق واحد لكل لاعب',
      'en': '{0} players selected — one team per player',
      'fr': '{0} joueurs sélectionnés — une équipe par joueur',
    },
    'step3_select_all': {'ar': 'تحديد الكل', 'en': 'Select all', 'fr': 'Tout sélectionner'},
    'step3_deselect_all': {'ar': 'إلغاء تحديد الكل', 'en': 'Deselect all', 'fr': 'Tout désélectionner'},
    'step3_add_player_tooltip': {'ar': 'إضافة لاعب جديد', 'en': 'Add a new player', 'fr': 'Ajouter un nouveau joueur'},
    'step3_search_hint': {'ar': 'ابحث عن لاعب...', 'en': 'Search for a player...', 'fr': 'Rechercher un joueur...'},
    'step3_empty': {'ar': 'لا يوجد لاعبون — أضف لاعبًا أولاً', 'en': 'No players — add one first', 'fr': "Aucun joueur — ajoutez-en un d'abord"},
    'step3_progress_need_more': {
      'ar': 'اختر {0} لاعبًا إضافيًا لإكمال {1} فرق البطولة.',
      'en': 'Choose {0} more players to complete the {1} tournament teams.',
      'fr': "Choisissez {0} joueurs de plus pour compléter les {1} équipes du tournoi.",
    },
    'step3_progress_too_many': {
      'ar': 'لديك {0} لاعبًا زيادة عن عدد الفرق المحدَّد ({1}) — ألغِ تحديد البعض للمتابعة.',
      'en': "You have {0} extra players beyond the set team count ({1}) — deselect some to continue.",
      'fr': "Vous avez {0} joueurs de trop par rapport aux {1} équipes prévues — désélectionnez-en pour continuer.",
    },
    'step3_over_limit': {
      'ar': 'عدد اللاعبين ({0}) أكبر من حجم مكتبة الفرق المتاحة لهذه البطولة ({1}). ألغِ تحديد {2} لاعبًا للمتابعة.',
      'en': 'The number of players ({0}) exceeds the available team library for this tournament ({1}). Deselect {2} players to continue.',
      'fr': "Le nombre de joueurs ({0}) dépasse la bibliothèque d'équipes disponible pour ce tournoi ({1}). Désélectionnez {2} joueurs pour continuer.",
    },
    'step3_swiss_need_more': {
      'ar': 'نظام "الدوري الموحد" (Swiss) يتطلب 16 لاعبًا على الأقل بعدد زوجي (اخترت {0} حتى الآن).',
      'en': 'The Swiss League format needs at least 16 players, in an even number (you have {0} so far).',
      'fr': "Le format de ligue suisse nécessite au moins 16 joueurs, en nombre pair (vous en avez {0} pour l'instant).",
    },
    'step3_swiss_too_many': {
      'ar': 'الحد الأقصى لنظام "الدوري الموحد" هو 36 لاعبًا (اخترت {0}).',
      'en': 'The maximum for the Swiss League format is 36 players (you have {0}).',
      'fr': "Le maximum pour le format de ligue suisse est de 36 joueurs (vous en avez {0}).",
    },
    'step3_swiss_odd': {
      'ar': 'يجب أن يكون العدد زوجيًا — أضِف أو أزل لاعبًا واحدًا ({0} حاليًا).',
      'en': 'The count must be even — add or remove one player ({0} currently).',
      'fr': "Le nombre doit être pair — ajoutez ou retirez un joueur ({0} actuellement).",
    },
    'step3_swiss_ready': {
      'ar': '✅ {0} فريقًا — كل فريق يلعب 8 مباريات. {1} يتأهلون مباشرة، و{2} يخوضون الملحق.',
      'en': '✅ {0} teams — each team plays 8 matches. {1} qualify directly, and {2} go through the playoff.',
      'fr': "✅ {0} équipes — chaque équipe joue 8 matchs. {1} se qualifient directement, et {2} passent par les barrages.",
    },

    // ------- الخطوة 4: توزيع الفرق -------
    'step4_choose_team_for': {'ar': 'اختر فريقًا لـ {0}', 'en': 'Choose a team for {0}', 'fr': 'Choisissez une équipe pour {0}'},
    'step4_taken': {'ar': 'محجوز', 'en': 'Taken', 'fr': 'Pris'},
    'step4_rename_title': {'ar': 'تعديل اسم الفريق', 'en': 'Edit team name', 'fr': "Modifier le nom de l'équipe"},
    'step4_redraw': {'ar': '🎲 إعادة القرعة', 'en': '🎲 Redraw', 'fr': '🎲 Retirer au sort'},
    'step4_confirmed': {'ar': 'تم الاعتماد', 'en': 'Confirmed', 'fr': 'Confirmé'},
    'step4_confirm_draw': {'ar': '✅ اعتماد القرعة', 'en': '✅ Confirm Draw', 'fr': '✅ Confirmer le tirage'},
    'step4_draw_complete': {'ar': '🎉 اكتملت القرعة!', 'en': '🎉 Draw complete!', 'fr': '🎉 Tirage terminé !'},
    'step4_manual_hint': {
      'ar': 'اضغط على كل لاعب لاختيار فريقه قبل الاعتماد.',
      'en': 'Tap each player to choose their team before confirming.',
      'fr': "Touchez chaque joueur pour choisir son équipe avant de confirmer.",
    },
    'step4_locked_hint': {
      'ar': 'لا يمكن تعديل الفرق بعد الاعتماد — احذف البطولة وأعد إنشاءها لتغييرها لاحقًا.',
      'en': "Teams can't be changed after confirming — delete and recreate the tournament to change them later.",
      'fr': "Les équipes ne peuvent plus être modifiées après confirmation — supprimez et recréez le tournoi pour les changer.",
    },
    'step4_choose_team_placeholder': {'ar': 'اختر فريقًا...', 'en': 'Choose a team...', 'fr': 'Choisissez une équipe...'},
    'step4_mode_random': {'ar': '🎲 عشوائي', 'en': '🎲 Random', 'fr': '🎲 Aléatoire'},
    'step4_mode_manual': {'ar': '✋ يدوي', 'en': '✋ Manual', 'fr': '✋ Manuel'},

    // ------- الخطوة 5: القوانين -------
    'tiebreak_points': {'ar': 'النقاط', 'en': 'Points', 'fr': 'Points'},
    'tiebreak_h2h': {'ar': 'المواجهات المباشرة', 'en': 'Head-to-head', 'fr': 'Confrontations directes'},
    'tiebreak_gd': {'ar': 'فارق الأهداف', 'en': 'Goal difference', 'fr': 'Différence de buts'},
    'tiebreak_gf': {'ar': 'الأهداف المسجلة', 'en': 'Goals scored', 'fr': 'Buts marqués'},
    'tiebreak_ga_fewest': {'ar': 'أقل أهداف مستقبلة', 'en': 'Fewest goals conceded', 'fr': 'Moins de buts encaissés'},
    'tiebreak_draw': {'ar': 'القرعة', 'en': 'Draw', 'fr': 'Tirage au sort'},
    'knockout_direct_pens': {'ar': 'مباشرة إلى ركلات الترجيح', 'en': 'Straight to penalties', 'fr': 'Directement aux tirs au but'},
    'knockout_et_pens': {'ar': 'أشواط إضافية ثم ركلات ترجيح', 'en': 'Extra time then penalties', 'fr': 'Prolongations puis tirs au but'},
    'knockout_replay': {'ar': 'إعادة المباراة', 'en': 'Replay the match', 'fr': 'Rejouer le match'},
    'step5_points_section': {'ar': 'نظام النقاط', 'en': 'Points System', 'fr': 'Système de points'},
    'step5_win': {'ar': 'الفوز', 'en': 'Win', 'fr': 'Victoire'},
    'step5_draw': {'ar': 'التعادل', 'en': 'Draw', 'fr': 'Match nul'},
    'step5_loss': {'ar': 'الخسارة', 'en': 'Loss', 'fr': 'Défaite'},
    'step5_tiebreak_section': {
      'ar': 'ترتيب كسر التعادل (اسحب لإعادة الترتيب)',
      'en': 'Tiebreaker order (drag to reorder)',
      'fr': 'Ordre des critères de départage (glisser pour réorganiser)',
    },
    'step5_home_away': {'ar': 'ذهاب وإياب', 'en': 'Home & Away', 'fr': 'Aller-retour'},
    'step5_home_away_sub': {
      'ar': 'إنشاء مباراة ثانية لكل مواجهة',
      'en': 'Create a second leg for every tie',
      'fr': 'Créer un match retour pour chaque confrontation',
    },
    'step5_qualifiers_section': {'ar': 'عدد المتأهلين من كل مجموعة', 'en': 'Qualifiers per group', 'fr': 'Qualifiés par groupe'},
    'step5_best_third_title': {
      'ar': '🥉 تأهيل أفضل أصحاب المركز الثالث',
      'en': '🥉 Qualify best third-placed teams',
      'fr': '🥉 Qualifier les meilleurs troisièmes',
    },
    'step5_best_third_sub': {
      'ar': 'كما في كأس أمم أفريقيا/أوروبا — يقارن أصحاب المركز الثالث ببعضهم عبر كل المجموعات',
      'en': 'Like AFCON/Euro — compares third-placed teams against each other across all groups',
      'fr': "Comme à la CAN/l'Euro — compare les troisièmes de chaque groupe entre eux",
    },
    'step5_best_third_count': {'ar': 'عدد المتأهلين منهم:', 'en': 'Number qualifying:', 'fr': 'Nombre qualifié :'},
    'step5_knockout_tiebreak_section': {
      'ar': 'نظام خروج المغلوب عند التعادل',
      'en': 'Knockout tiebreaker system',
      'fr': "Système de départage en phase à élimination directe",
    },
    'step5_save_template': {'ar': '💾 حفظ كقالب', 'en': '💾 Save as Template', 'fr': '💾 Enregistrer comme modèle'},
    'step5_save_template_title': {'ar': 'حفظ القوانين كقالب', 'en': 'Save Rules as Template', 'fr': 'Enregistrer les règles comme modèle'},
    'step5_save_template_hint': {'ar': 'مثلاً: بطولة المقهى', 'en': 'e.g. Café Tournament', 'fr': 'ex. : Tournoi du café'},
    'step5_template_saved': {
      'ar': 'تم حفظ القالب "{0}"',
      'en': 'Template "{0}" saved',
      'fr': 'Modèle « {0} » enregistré',
    },
    'rules_level_official': {'ar': 'رسمي 100%', 'en': '100% Official', 'fr': '100 % officiel'},
    'rules_level_modified': {'ar': 'معدل', 'en': 'Modified', 'fr': 'Modifié'},
    'rules_level_custom': {'ar': 'مخصص بالكامل', 'en': 'Fully Custom', 'fr': 'Entièrement personnalisé'},
    'rules_level_prefix': {'ar': 'مستوى القوانين: {0}', 'en': 'Rules level: {0}', 'fr': 'Niveau des règles : {0}'},

    // ------- الخطوة 6: المراجعة -------
    'step6_create_failed_title': {'ar': 'تعذّر إنشاء البطولة', 'en': 'Could not create tournament', 'fr': 'Impossible de créer le tournoi'},
    'step6_ok': {'ar': 'حسنًا', 'en': 'OK', 'fr': "D'accord"},
    'step6_unexpected_error': {
      'ar': 'حدث خطأ غير متوقع أثناء إنشاء البطولة: {0}',
      'en': 'Unexpected error while creating the tournament: {0}',
      'fr': "Erreur inattendue lors de la création du tournoi : {0}",
    },
    'step6_official_badge': {'ar': 'بطولة رسمية', 'en': 'Official tournament', 'fr': 'Tournoi officiel'},
    'step6_custom_name_badge': {'ar': 'بطولة مخصصة الاسم', 'en': 'Custom-named tournament', 'fr': 'Tournoi au nom personnalisé'},
    'step6_players_count': {'ar': 'عدد اللاعبين', 'en': 'Number of players', 'fr': 'Nombre de joueurs'},
    'step6_teams_count': {'ar': 'عدد الفرق', 'en': 'Number of teams', 'fr': "Nombre d'équipes"},
    'step6_date': {'ar': 'تاريخ البطولة', 'en': 'Tournament date', 'fr': 'Date du tournoi'},
    'step6_not_set': {'ar': 'غير محدد', 'en': 'Not set', 'fr': 'Non défini'},
    'step6_rules_level': {'ar': 'مستوى القوانين', 'en': 'Rules level', 'fr': 'Niveau des règles'},
    'step6_notes': {'ar': 'ملاحظات', 'en': 'Notes', 'fr': 'Notes'},
    'step6_teams_section': {'ar': '👥 الفرق المشاركة', 'en': '👥 Participating Teams', 'fr': '👥 Équipes participantes'},
    'step6_creating': {'ar': 'جارٍ الإنشاء...', 'en': 'Creating...', 'fr': 'Création en cours...'},
    'step6_create_tournament': {'ar': '🏆 إنشاء البطولة', 'en': '🏆 Create Tournament', 'fr': '🏆 Créer le tournoi'},

    // ------- المباريات (تبويب) -------
    'matches_none_yet': {'ar': 'لا توجد مباريات بعد', 'en': 'No matches yet', 'fr': 'Aucun match pour le moment'},
    'matches_view_normal': {'ar': 'عرض عادي', 'en': 'Normal view', 'fr': 'Vue normale'},
    'matches_view_compact': {
      'ar': 'عرض مضغوط (لقطة شاشة لكل المباريات)',
      'en': 'Compact view (screenshot of all matches)',
      'fr': 'Vue compacte (capture de tous les matchs)',
    },
    'matches_reset_round_tooltip': {'ar': 'إعادة ضبط الجولة', 'en': 'Reset round', 'fr': 'Réinitialiser la journée'},
    'matches_none_in_round': {'ar': 'لا توجد مباريات في هذه الجولة', 'en': 'No matches in this round', 'fr': 'Aucun match dans cette journée'},
    'matches_reset_round_confirm': {
      'ar': 'سيتم حذف جميع نتائج الجولة {0} فقط. هل أنت متأكد؟',
      'en': 'This will delete all results for round {0} only. Are you sure?',
      'fr': 'Cela supprimera uniquement les résultats de la journée {0}. Êtes-vous sûr ?',
    },
    'matches_round_label': {'ar': 'الجولة {0}', 'en': 'Round {0}', 'fr': 'Journée {0}'},
    'matches_progress': {
      'ar': '✅ {0} مباريات انتهت | ⏳ {1} متبقية',
      'en': '✅ {0} matches finished | ⏳ {1} remaining',
      'fr': '✅ {0} matchs terminés | ⏳ {1} restants',
    },
    'matches_quick_entry': {'ar': '⚡ سريع', 'en': '⚡ Quick', 'fr': '⚡ Rapide'},
    'matches_postponed': {'ar': '📌 مؤجلة', 'en': '📌 Postponed', 'fr': '📌 Reportée'},
    'matches_edit_result': {'ar': 'تعديل النتيجة', 'en': 'Edit result', 'fr': 'Modifier le résultat'},
    'matches_postpone': {'ar': '📌 تأجيل المباراة', 'en': '📌 Postpone match', 'fr': '📌 Reporter le match'},
    'matches_enter_valid_result': {'ar': 'أدخل نتيجة صحيحة', 'en': 'Enter a valid result', 'fr': 'Entrez un résultat valide'},
    'matches_result_saved': {'ar': '✅ تم حفظ النتيجة', 'en': '✅ Result saved', 'fr': '✅ Résultat enregistré'},

    // ------- الترتيب (تبويب) -------
    'standings_no_table_cup': {
      'ar': 'لا يوجد جدول ترتيب لبطولات الكأس',
      'en': 'No standings table for cup tournaments',
      'fr': 'Pas de classement pour les tournois à élimination directe',
    },
    'standings_group_label': {'ar': 'مجموعة {0}', 'en': 'Group {0}', 'fr': 'Groupe {0}'},
    'standings_view_single': {'ar': 'عرض مجموعة واحدة', 'en': 'Show one group', 'fr': 'Afficher un groupe'},
    'standings_view_all': {'ar': 'عرض كل المجموعات دفعة واحدة', 'en': 'Show all groups at once', 'fr': 'Afficher tous les groupes'},
    'col_player': {'ar': 'اللاعب', 'en': 'Player', 'fr': 'Joueur'},
    'col_played': {'ar': 'لعب', 'en': 'P', 'fr': 'J'},
    'col_won': {'ar': 'فاز', 'en': 'W', 'fr': 'V'},
    'col_drawn': {'ar': 'تعادل', 'en': 'D', 'fr': 'N'},
    'col_lost': {'ar': 'خسر', 'en': 'L', 'fr': 'D'},
    'col_gf': {'ar': 'له', 'en': 'GF', 'fr': 'BP'},
    'col_ga': {'ar': 'عليه', 'en': 'GA', 'fr': 'BC'},
    'col_gd': {'ar': 'الفرق', 'en': 'GD', 'fr': 'Diff'},
    'col_points': {'ar': 'نقاط', 'en': 'Pts', 'fr': 'Pts'},

    // ------- الإحصائيات (تبويب) -------
    'stats_none_yet': {
      'ar': 'لا توجد مباريات منتهية بعد لعرض الإحصائيات',
      'en': 'No finished matches yet to show statistics',
      'fr': 'Aucun match terminé pour afficher les statistiques',
    },
    'stats_total_matches': {'ar': 'عدد المباريات', 'en': 'Total Matches', 'fr': 'Total des matchs'},
    'stats_total_goals': {'ar': 'عدد الأهداف', 'en': 'Total Goals', 'fr': 'Total des buts'},
    'stats_avg_goals': {'ar': 'معدل الأهداف/مباراة', 'en': 'Goals / Match Avg.', 'fr': 'Moy. buts / match'},
    'stats_remaining_matches': {'ar': 'المباريات المتبقية', 'en': 'Remaining Matches', 'fr': 'Matchs restants'},
    'stats_biggest_win': {'ar': '🔥 أكبر فوز', 'en': '🔥 Biggest Win', 'fr': '🔥 Plus grande victoire'},
    'stats_most_goals': {'ar': '⚽ أكثر مباراة أهدافًا', 'en': '⚽ Highest-Scoring Match', 'fr': '⚽ Match le plus prolifique'},
    'stats_least_goals': {'ar': '🛡️ أقل مباراة أهدافًا', 'en': '🛡️ Lowest-Scoring Match', 'fr': '🛡️ Match le moins prolifique'},

    // ------- نافذة إدخال النتيجة -------
    'result_invalid': {'ar': 'يرجى إدخال نتيجة صحيحة (أرقام موجبة).', 'en': 'Please enter a valid result (non-negative numbers).', 'fr': 'Veuillez entrer un résultat valide (nombres positifs).'},
    'result_need_extra_time_answer': {
      'ar': 'يرجى تحديد ما إذا انتهت المباراة بعد الأشواط الإضافية.',
      'en': 'Please specify whether the match ended after extra time.',
      'fr': "Veuillez préciser si le match s'est terminé après prolongations.",
    },
    'result_invalid_penalties': {
      'ar': 'يجب إدخال نتيجة ركلات ترجيح صحيحة وغير متعادلة.',
      'en': 'Please enter a valid, non-drawn penalty shootout result.',
      'fr': 'Veuillez entrer un résultat de tirs au but valide et non nul.',
    },
    'result_extra_time_question': {
      'ar': 'هل انتهت المباراة بعد الأشواط الإضافية؟',
      'en': 'Did the match end after extra time?',
      'fr': 'Le match s\'est-il terminé après prolongations ?',
    },
    'result_needs_penalties': {'ar': 'لا، تحتاج ركلات ترجيح', 'en': 'No, needs penalties', 'fr': 'Non, tirs au but nécessaires'},
    'result_penalties_title': {'ar': 'ركلات الترجيح', 'en': 'Penalty Shootout', 'fr': 'Tirs au but'},
    'result_save': {'ar': '✅ حفظ النتيجة', 'en': '✅ Save Result', 'fr': '✅ Enregistrer le résultat'},

    // ------- الرئيسية (تبويب داخل البطولة) -------
    'home_next_match': {'ar': '⏭️ المباراة القادمة', 'en': '⏭️ Next Match', 'fr': '⏭️ Prochain match'},
    'home_stat_matches': {'ar': 'المباريات', 'en': 'Matches', 'fr': 'Matchs'},
    'home_stat_goals': {'ar': 'الأهداف', 'en': 'Goals', 'fr': 'Buts'},
    'home_stat_remaining': {'ar': 'المتبقي', 'en': 'Remaining', 'fr': 'Restants'},

    // ------- شجرة خروج المغلوب -------
    'stage_playoff': {'ar': 'الملحق', 'en': 'Playoff', 'fr': 'Barrages'},
    'stage_r32': {'ar': 'دور الـ32', 'en': 'Round of 32', 'fr': '32es de finale'},
    'stage_r16': {'ar': 'دور الـ16', 'en': 'Round of 16', 'fr': '16es de finale'},
    'stage_qf': {'ar': 'ربع النهائي', 'en': 'Quarter-final', 'fr': 'Quart de finale'},
    'stage_sf': {'ar': 'نصف النهائي', 'en': 'Semi-final', 'fr': 'Demi-finale'},
    'stage_final': {'ar': 'النهائي', 'en': 'Final', 'fr': 'Finale'},
    'bracket_title_full': {'ar': '🏆 شجرة خروج المغلوب', 'en': '🏆 Knockout Bracket', 'fr': '🏆 Tableau à élimination directe'},
    'bracket_none_yet': {'ar': 'لا توجد أدوار إقصائية بعد', 'en': 'No knockout rounds yet', 'fr': "Pas encore de phase à élimination directe"},
    'bracket_two_legs': {'ar': 'ذهاب وإياب', 'en': 'Home & Away', 'fr': 'Aller-retour'},
    'bracket_final_label': {'ar': '🏆 النهائي', 'en': '🏆 Final', 'fr': '🏆 Finale'},
    'bracket_champion_label': {'ar': '🏆 البطل', 'en': '🏆 Champion', 'fr': '🏆 Champion'},
    'bracket_champion_placeholder': {'ar': 'البطل', 'en': 'Champion', 'fr': 'Champion'},

    // ------- أرشيف البطولة -------
    'archive_teams_label': {'ar': 'الفرق', 'en': 'Teams', 'fr': 'Équipes'},
    'archive_all_results': {'ar': 'كل النتائج', 'en': 'All Results', 'fr': 'Tous les résultats'},

    // ------- إضافة/تعديل لاعب -------
    'player_name_required': {'ar': 'يجب إدخال اسم اللاعب.', 'en': 'Player name is required.', 'fr': 'Le nom du joueur est requis.'},
    'player_unexpected_error': {'ar': 'حدث خطأ غير متوقع.', 'en': 'An unexpected error occurred.', 'fr': "Une erreur inattendue s'est produite."},
    'player_duplicate_title': {'ar': 'يوجد لاعب بنفس الاسم', 'en': 'A player with this name exists', 'fr': 'Un joueur porte déjà ce nom'},
    'player_duplicate_message': {
      'ar': 'يوجد لاعب مسجّل مسبقًا باسم "{0}".\nهل تريد إنشاء لاعب آخر بنفس الاسم؟',
      'en': 'A player named "{0}" is already registered.\nDo you want to create another player with the same name?',
      'fr': 'Un joueur nommé « {0} » est déjà enregistré.\nVoulez-vous créer un autre joueur du même nom ?',
    },
    'player_duplicate_confirm': {'ar': 'نعم، أنشئ لاعبًا آخر', 'en': 'Yes, create another', 'fr': 'Oui, en créer un autre'},
    'player_edit_title': {'ar': 'تعديل اللاعب', 'en': 'Edit Player', 'fr': 'Modifier le joueur'},
    'player_add_title': {'ar': 'إضافة لاعب جديد', 'en': 'Add New Player', 'fr': 'Ajouter un joueur'},
    'player_name_label': {'ar': 'اسم اللاعب *', 'en': 'Player name *', 'fr': 'Nom du joueur *'},
    'player_choose_logo': {'ar': 'اختيار شعار', 'en': 'Choose Logo', 'fr': 'Choisir un logo'},
    'player_photo_from_phone': {'ar': 'صورة من الهاتف', 'en': 'Photo from Phone', 'fr': 'Photo depuis le téléphone'},
    'player_save_changes': {'ar': 'حفظ التعديلات', 'en': 'Save Changes', 'fr': 'Enregistrer les modifications'},
    'player_add_button': {'ar': 'إضافة اللاعب', 'en': 'Add Player', 'fr': 'Ajouter le joueur'},

    // ------- اختيار شعار -------
    'logo_picker_title': {'ar': '🖼️ اختيار شعار', 'en': '🖼️ Choose a Logo', 'fr': '🖼️ Choisir un logo'},
    'logo_picker_search_hint': {'ar': 'ابحث باسم الفريق أو المنتخب...', 'en': 'Search by club or national team name...', 'fr': "Rechercher un club ou une sélection..."},
    'logo_picker_no_results': {'ar': 'لا توجد نتائج', 'en': 'No results', 'fr': 'Aucun résultat'},

    // ------- تفاصيل اللاعب -------
    'player_cannot_delete_title': {'ar': 'لا يمكن حذف اللاعب', 'en': 'Cannot Delete Player', 'fr': 'Impossible de supprimer le joueur'},
    'player_cannot_delete_message': {
      'ar': 'لأنه يشارك في بطولة نشطة حاليًا.',
      'en': "Because they're currently taking part in an active tournament.",
      'fr': "Car il participe actuellement à un tournoi en cours.",
    },
    'player_delete_title': {'ar': 'حذف اللاعب', 'en': 'Delete Player', 'fr': 'Supprimer le joueur'},
    'player_delete_confirm': {
      'ar': 'هل أنت متأكد من حذف "{0}"؟ لا يمكن التراجع عن هذا الإجراء.',
      'en': 'Are you sure you want to delete "{0}"? This cannot be undone.',
      'fr': 'Voulez-vous vraiment supprimer « {0} » ? Cette action est irréversible.',
    },
    'player_not_found': {'ar': 'تعذّر إيجاد اللاعب', 'en': 'Player not found', 'fr': 'Joueur introuvable'},
    'player_added_on': {
      'ar': 'أُضيف بتاريخ {0}',
      'en': 'Added on {0}',
      'fr': 'Ajouté le {0}',
    },
    'player_no_tournaments_yet': {
      'ar': 'لم يشارك هذا اللاعب في أي بطولة بعد.',
      'en': "This player hasn't taken part in any tournament yet.",
      'fr': "Ce joueur n'a encore participé à aucun tournoi.",
    },
    'player_legend_badge': {'ar': '⭐ أسطورة eGaming', 'en': '⭐ eGaming Legend', 'fr': '⭐ Légende eGaming'},
    'player_rivalries_section': {'ar': '🤝 المواجهات المباشرة', 'en': '🤝 Head-to-Head', 'fr': '🤝 Confrontations directes'},
    'player_history_section': {'ar': '🏆 سجل البطولات', 'en': '🏆 Tournament History', 'fr': '🏆 Historique des tournois'},
    'player_achievements_section': {'ar': '🏅 الإنجازات', 'en': '🏅 Achievements', 'fr': '🏅 Récompenses'},
    'result_champion': {'ar': '🥇 البطل', 'en': '🥇 Champion', 'fr': '🥇 Champion'},
    'result_runner_up': {'ar': '🥈 الوصيف', 'en': '🥈 Runner-up', 'fr': '🥈 Finaliste'},
    'result_third_place': {'ar': '🥉 الثالث', 'en': '🥉 Third Place', 'fr': '🥉 Troisième place'},
    'result_participant': {'ar': 'مشارك', 'en': 'Participant', 'fr': 'Participant'},
    'stat_tournaments': {'ar': 'عدد البطولات', 'en': 'Tournaments', 'fr': 'Tournois'},
    'stat_titles': {'ar': 'الألقاب', 'en': 'Titles', 'fr': 'Titres'},
    'stat_runner_up': {'ar': 'الوصافة', 'en': 'Runner-up', 'fr': 'Finales perdues'},
    'stat_third_place': {'ar': 'المركز الثالث', 'en': 'Third Place', 'fr': 'Troisièmes places'},
    'stat_matches': {'ar': 'المباريات', 'en': 'Matches', 'fr': 'Matchs'},
    'stat_wins': {'ar': 'الانتصارات', 'en': 'Wins', 'fr': 'Victoires'},
    'stat_draws': {'ar': 'التعادلات', 'en': 'Draws', 'fr': 'Nuls'},
    'stat_losses': {'ar': 'الهزائم', 'en': 'Losses', 'fr': 'Défaites'},
    'stat_goals_for': {'ar': 'الأهداف المسجلة', 'en': 'Goals Scored', 'fr': 'Buts marqués'},
    'stat_goals_against': {'ar': 'الأهداف المستقبلة', 'en': 'Goals Conceded', 'fr': 'Buts encaissés'},
    'stat_goal_diff': {'ar': 'فارق الأهداف', 'en': 'Goal Difference', 'fr': 'Différence de buts'},
    'stat_win_rate': {'ar': 'نسبة الفوز', 'en': 'Win Rate', 'fr': 'Taux de victoire'},
    'rivalry_win': {'ar': 'فوز', 'en': 'Win', 'fr': 'Victoire'},
    'rivalry_draw': {'ar': 'تعادل', 'en': 'Draw', 'fr': 'Nul'},
    'rivalry_loss': {'ar': 'خسارة', 'en': 'Loss', 'fr': 'Défaite'},
    'rivalry_goals': {'ar': 'الأهداف', 'en': 'Goals', 'fr': 'Buts'},

    // ------- بطاقة اللاعب -------
    'card_tournaments_count': {'ar': '{0} بطولة', 'en': '{0} tournaments', 'fr': '{0} tournois'},
    'card_titles_count': {'ar': '{0} لقب', 'en': '{0} titles', 'fr': '{0} titres'},
    'card_matches_count': {'ar': '{0} مباراة', 'en': '{0} matches', 'fr': '{0} matchs'},

    // ------- معاينة صورة المشاركة -------
    'share_preview_title': {'ar': '📸 صورة المشاركة', 'en': '📸 Share Image', 'fr': '📸 Image à partager'},
    'share_generating': {'ar': 'جارٍ توليد الصورة...', 'en': 'Generating image...', 'fr': "Génération de l'image..."},
    'share_gen_failed': {'ar': 'تعذّر توليد الصورة. حاول مرة أخرى.', 'en': 'Could not generate the image. Please try again.', 'fr': "Impossible de générer l'image. Réessayez."},
    'share_saved': {'ar': '✅ تم الحفظ في المعرض', 'en': '✅ Saved to gallery', 'fr': '✅ Enregistré dans la galerie'},
    'share_save_failed': {'ar': 'تعذّر الحفظ — تأكد من صلاحيات المعرض', 'en': 'Could not save — check gallery permissions', 'fr': "Échec de l'enregistrement — vérifiez les autorisations"},
    'share_regenerate': {'ar': 'إعادة الإنشاء', 'en': 'Regenerate', 'fr': 'Régénérer'},
    'share_save_to_phone': {'ar': 'حفظ في الهاتف', 'en': 'Save to Phone', 'fr': "Enregistrer sur le téléphone"},
    'share_now': {'ar': 'مشاركة الآن', 'en': 'Share Now', 'fr': 'Partager maintenant'},

    // ------- محتوى صور المشاركة -------
    'sharecard_bracket_subtitle': {'ar': 'شجرة خروج المغلوب', 'en': 'Knockout Bracket', 'fr': 'Tableau à élimination directe'},
    'sharecard_matches_subtitle': {
      'ar': 'الجولة {0}  •  {1} مباراة',
      'en': 'Round {0}  •  {1} matches',
      'fr': 'Journée {0}  •  {1} matchs',
    },
    'sharecard_standings_subtitle_multi': {'ar': 'جدول الترتيب — {0} مجموعات', 'en': 'Standings — {0} groups', 'fr': 'Classement — {0} groupes'},
    'sharecard_standings_subtitle_single': {'ar': 'جدول الترتيب', 'en': 'Standings', 'fr': 'Classement'},
  };

  static String t(String key, Locale locale) {
    final entry = _values[key];
    if (entry == null) return key;
    return entry[locale.languageCode] ?? entry['ar']!;
  }

  /// نسخة تدعم استبدال عناصر نائبة {0}, {1}... داخل نص مترجَم (لأعداد
  /// ديناميكية مثل "تم اختيار 3 لاعبين")
  static String tp(String key, Locale locale, List<Object> params) {
    var text = t(key, locale);
    for (var i = 0; i < params.length; i++) {
      text = text.replaceAll('{$i}', '${params[i]}');
    }
    return text;
  }
}

/// اختصار مريح: `context.tr('key')` بدل استدعاء AppStrings.t يدويًا في كل مرة
extension AppStringsExtension on BuildContext {
  String tr(String key) => AppStrings.t(key, Localizations.localeOf(this));
  String trp(String key, List<Object> params) => AppStrings.tp(key, Localizations.localeOf(this), params);
}
