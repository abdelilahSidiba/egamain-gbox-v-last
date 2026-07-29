import 'package:flutter/material.dart';

/// نظام التصميم الموحّد لتطبيق eGaming — مستوحى من هوية eFootball البصرية:
/// خلفية داكنة كحلية شبه سوداء، لمسات ذهبية/زرقاء متوهّجة، بطاقات محدَّدة
/// بحدود ملوّنة، وأزرار متدرّجة على شكل كبسولة.
class AppTheme {
  AppTheme._();

  // ألوان أساسية —————————————————————————————————————————————
  static const Color primarySeed = Color(0xFF2F6FED);

  /// أزرق مضيء (الحالة النشطة، الروابط، الأزرار الثانوية)
  static const Color accentBlue = Color(0xFF2F7DFF);
  static const Color accentBlueDark = Color(0xFF1B4FCC);

  /// ذهبي (أزرار الإجراء الرئيسية، الشارات المميزة)
  static const Color accentGold = Color(0xFFFFC531);
  static const Color accentGoldDark = Color(0xFFE6A400);

  /// أخضر (اكتمال / نجاح)
  static const Color accentGreen = Color(0xFF2ECC71);

  /// أحمر (تحذير / حذف)
  static const Color accentRed = Color(0xFFE53950);

  /// خلفية التطبيق الداكنة شبه السوداء
  static const Color bgDarkest = Color(0xFF060A16);
  static const Color bgDark = Color(0xFF0A1020);
  static const Color surfaceDark = Color(0xFF0F1830);
  static const Color surfaceDarkAlt = Color(0xFF131D3A);

  /// نص ثانوي رمادي مزرق
  static const Color textMuted = Color(0xFF8B96B4);

  static const double radiusMd = 14;
  static const double radiusLg = 18;
  static const double radiusPill = 100;

  // تدرّجات جاهزة ————————————————————————————————————————————
  static const LinearGradient goldGradient = LinearGradient(
    colors: [accentGold, accentGoldDark],
    begin: Alignment.centerRight,
    end: Alignment.centerLeft,
  );

  static const LinearGradient blueGradient = LinearGradient(
    colors: [accentBlue, accentBlueDark],
    begin: Alignment.centerRight,
    end: Alignment.centerLeft,
  );

  static const LinearGradient heroBackgroundGradient = LinearGradient(
    colors: [Color(0xFF0B1640), bgDarkest],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  /// حدود بطاقة متوهّجة بلون مُعطى — متكيّفة تلقائيًا مع الوضع الداكن/الفاتح
  static BoxDecoration cardDecoration(
    BuildContext context, {
    Color borderColor = accentBlue,
    double opacity = 0.35,
    Color? fill,
    double radius = radiusMd,
    bool glow = false,
  }) {
    return BoxDecoration(
      color: fill ?? (isDark(context) ? surfaceDark : Colors.white),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: borderColor.withValues(alpha: opacity), width: 1.2),
      boxShadow: glow
          ? [
              BoxShadow(
                color: borderColor.withValues(alpha: 0.25),
                blurRadius: 16,
                spreadRadius: 1,
              ),
            ]
          : null,
    );
  }

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: primarySeed,
      brightness: brightness,
      primary: accentBlue,
      secondary: accentGold,
      surface: isDark ? surfaceDark : Colors.white,
    );

    final scaffoldBg = isDark ? bgDarkest : const Color(0xFFF3F5FA);
    final cardBg = isDark ? surfaceDark : Colors.white;
    final onSurface = isDark ? Colors.white : const Color(0xFF141826);
    final muted = isDark ? textMuted : const Color(0xFF6B7386);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffoldBg,
      splashFactory: InkRipple.splashFactory,
      textTheme: TextTheme(
        headlineSmall: TextStyle(fontWeight: FontWeight.w800, color: onSurface, fontSize: 20),
        titleLarge: TextStyle(fontWeight: FontWeight.w800, color: onSurface, fontSize: 18),
        titleMedium: TextStyle(fontWeight: FontWeight.w700, color: onSurface, fontSize: 15),
        bodyMedium: TextStyle(color: onSurface, fontSize: 14),
        bodySmall: TextStyle(color: muted, fontSize: 12),
        labelLarge: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: scaffoldBg,
        foregroundColor: onSurface,
        titleTextStyle: TextStyle(
          color: onSurface,
          fontWeight: FontWeight.w800,
          fontSize: 18,
        ),
        iconTheme: IconThemeData(color: isDark ? accentGold : accentBlueDark),
      ),
      cardTheme: CardThemeData(
        color: cardBg,
        elevation: 0,
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          side: BorderSide(
            color: (isDark ? accentBlue : accentBlueDark).withValues(alpha: isDark ? 0.28 : 0.15),
          ),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.08),
        thickness: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? surfaceDark : Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: BorderSide(color: (isDark ? accentBlue : accentBlueDark).withValues(alpha: 0.35)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: BorderSide(color: (isDark ? accentBlue : accentBlueDark).withValues(alpha: 0.35)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: accentGold, width: 1.6),
        ),
        hintStyle: TextStyle(color: muted),
        labelStyle: TextStyle(color: muted),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accentGold,
          foregroundColor: const Color(0xFF16130A),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
          shape: const StadiumBorder(),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: isDark ? Colors.white : onSurface,
          side: BorderSide(color: (isDark ? accentBlue : accentBlueDark).withValues(alpha: 0.55)),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          shape: const StadiumBorder(),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: accentBlue,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: accentGold,
        foregroundColor: Color(0xFF16130A),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: isDark ? surfaceDarkAlt : const Color(0xFFEFF2F8),
        labelStyle: TextStyle(color: onSurface, fontSize: 12, fontWeight: FontWeight.w600),
        side: BorderSide.none,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        shape: const StadiumBorder(),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? accentGold : muted,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? accentGold.withValues(alpha: 0.4)
              : muted.withValues(alpha: 0.25),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? accentBlue : Colors.transparent,
        ),
        side: BorderSide(color: accentBlue.withValues(alpha: 0.7), width: 1.4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? accentBlue : muted,
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: accentGold,
        circularTrackColor: Color(0x33FFC531),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: isDark ? bgDark : Colors.white,
        selectedItemColor: accentGold,
        unselectedItemColor: muted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 11),
        unselectedLabelStyle: const TextStyle(fontSize: 11),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark ? bgDark : Colors.white,
        indicatorColor: accentGold.withValues(alpha: 0.16),
        labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: states.contains(WidgetState.selected) ? accentGold : muted,
            )),
        iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
              color: states.contains(WidgetState.selected) ? accentGold : muted,
            )),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: isDark ? surfaceDark : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusLg)),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: isDark ? accentGold : accentBlueDark,
        textColor: onSurface,
      ),
    );
  }

  /// يحوّل كود لون Hex (#RRGGBB) إلى Color، مع لون افتراضي عند الفشل
  static Color colorFromHex(String? hex, {Color fallback = primarySeed}) {
    if (hex == null || hex.isEmpty) return fallback;
    var cleaned = hex.replaceAll('#', '');
    if (cleaned.length == 6) cleaned = 'FF$cleaned';
    final value = int.tryParse(cleaned, radix: 16);
    if (value == null) return fallback;
    return Color(value);
  }

  // ألوان متكيّفة مع الوضع (داكن/فاتح) ————————————————————————
  // تُستخدم هذه بدل الألوان الثابتة (Colors.white، textMuted، surfaceDark...)
  // في أي نص أو خلفية تجلس مباشرة فوق خلفية الشاشة، لضمان عدم اختفاء أي
  // كتابة عند التبديل للوضع الفاتح، مع بقاء بطاقات eFootball المميزة
  // (GlowCard) بمظهرها الغامق المقصود في كلا الوضعين — تمامًا كواجهة
  // eFootball نفسها التي لا تتغيّر بتغيّر وضع الجهاز.
  static bool isDark(BuildContext context) => Theme.of(context).brightness == Brightness.dark;

  /// خلفية الشاشة (Scaffold) — تتغيّر فعليًا بين الوضعين
  static Color bg(BuildContext context) => isDark(context) ? bgDarkest : const Color(0xFFF3F5FA);

  /// خلفية شريط سفلي/عناصر تنقّل مشابهة
  static Color navBg(BuildContext context) => isDark(context) ? bgDark : Colors.white;

  /// النص الأساسي فوق خلفية الشاشة العادية (خارج البطاقات الغامقة)
  static Color textOnBg(BuildContext context) => isDark(context) ? Colors.white : const Color(0xFF141826);

  /// النص الثانوي فوق خلفية الشاشة العادية
  static Color textMutedOnBg(BuildContext context) => isDark(context) ? textMuted : const Color(0xFF6B7386);
}
