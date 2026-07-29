import '../models/enums.dart';

/// عنصر بيانات فريق/منتخب جاهز داخل مكتبة التطبيق
class OfficialTeamData {
  final String name;
  final String colorHex;
  /// علم الدولة (Unicode) — للمنتخبات فقط
  final String? flagEmoji;
  /// اختصار من 3 أحرف بنمط eFootball/EA FC — للأندية فقط
  final String? shortCode;
  /// لون ثانوي (إطار الشارة) — للأندية، اختياري
  final String? secondaryColorHex;

  const OfficialTeamData(
    this.name,
    this.colorHex, {
    this.flagEmoji,
    this.shortCode,
    this.secondaryColorHex,
  });

  bool get isNationalTeam => flagEmoji != null;
  bool get isClub => shortCode != null;
}

/// مكتبة الفرق والمنتخبات الرسمية المدمجة داخل التطبيق (الفصل 2.4 / 3.4)
/// لا تحتاج إلى إنترنت أبدًا — كل القوائم مكتوبة مباشرة هنا.
///
/// ملاحظة تقنية: القوائم هنا تحتوي على الاسم واللون المميز فقط (بدل شعارات
/// PNG حقيقية غير متوفرة في هذه البيئة). عند إضافة الشعارات الحقيقية لاحقًا،
/// يكفي إضافة حقل `assetPath` هنا وربطه بمسار الصورة داخل assets/logos/.
class OfficialTournamentData {
  // 🌍 كأس العالم — أشهر 32 منتخبًا
  static const List<OfficialTeamData> worldCupNations = [
    OfficialTeamData('البرازيل', '#FFDF00', flagEmoji: '🇧🇷'),
    OfficialTeamData('الأرجنتين', '#75AADB', flagEmoji: '🇦🇷'),
    OfficialTeamData('فرنسا', '#0055A4', flagEmoji: '🇫🇷'),
    OfficialTeamData('ألمانيا', '#1C1C1C', flagEmoji: '🇩🇪'),
    OfficialTeamData('إسبانيا', '#C60B1E', flagEmoji: '🇪🇸'),
    OfficialTeamData('إنجلترا', '#CF081F', flagEmoji: '🏴󠁧󠁢󠁥󠁮󠁧󠁿'),
    OfficialTeamData('البرتغال', '#046A38', flagEmoji: '🇵🇹'),
    OfficialTeamData('هولندا', '#FF6600', flagEmoji: '🇳🇱'),
    OfficialTeamData('بلجيكا', '#ED2939', flagEmoji: '🇧🇪'),
    OfficialTeamData('إيطاليا', '#0066CC', flagEmoji: '🇮🇹'),
    OfficialTeamData('المغرب', '#C1272D', flagEmoji: '🇲🇦'),
    OfficialTeamData('كرواتيا', '#FF0000', flagEmoji: '🇭🇷'),
    OfficialTeamData('اليابان', '#BC002D', flagEmoji: '🇯🇵'),
    OfficialTeamData('كوريا الجنوبية', '#C60C30', flagEmoji: '🇰🇷'),
    OfficialTeamData('السعودية', '#006C35', flagEmoji: '🇸🇦'),
    OfficialTeamData('المكسيك', '#006847', flagEmoji: '🇲🇽'),
    OfficialTeamData('الولايات المتحدة', '#3C3B6E', flagEmoji: '🇺🇸'),
    OfficialTeamData('أستراليا', '#FFCD00', flagEmoji: '🇦🇺'),
    OfficialTeamData('سويسرا', '#FF0000', flagEmoji: '🇨🇭'),
    OfficialTeamData('الدنمارك', '#C60C30', flagEmoji: '🇩🇰'),
    OfficialTeamData('السنغال', '#00853F', flagEmoji: '🇸🇳'),
    OfficialTeamData('غانا', '#CE1126', flagEmoji: '🇬🇭'),
    OfficialTeamData('تونس', '#E70013', flagEmoji: '🇹🇳'),
    OfficialTeamData('الجزائر', '#006233', flagEmoji: '🇩🇿'),
    OfficialTeamData('مصر', '#C8102E', flagEmoji: '🇪🇬'),
    OfficialTeamData('نيجيريا', '#008751', flagEmoji: '🇳🇬'),
    OfficialTeamData('كولومبيا', '#FCD116', flagEmoji: '🇨🇴'),
    OfficialTeamData('الأوروغواي', '#7CB9E8', flagEmoji: '🇺🇾'),
    OfficialTeamData('تشيلي', '#D52B1E', flagEmoji: '🇨🇱'),
    OfficialTeamData('بولندا', '#DC143C', flagEmoji: '🇵🇱'),
    OfficialTeamData('صربيا', '#C6363C', flagEmoji: '🇷🇸'),
    OfficialTeamData('كندا', '#FF0000', flagEmoji: '🇨🇦'),
  ];

  // 🌍 كأس أمم إفريقيا
  static const List<OfficialTeamData> africaCupNations = [
    OfficialTeamData('المغرب', '#C1272D', flagEmoji: '🇲🇦'),
    OfficialTeamData('مصر', '#C8102E', flagEmoji: '🇪🇬'),
    OfficialTeamData('الجزائر', '#006233', flagEmoji: '🇩🇿'),
    OfficialTeamData('تونس', '#E70013', flagEmoji: '🇹🇳'),
    OfficialTeamData('السنغال', '#00853F', flagEmoji: '🇸🇳'),
    OfficialTeamData('نيجيريا', '#008751', flagEmoji: '🇳🇬'),
    OfficialTeamData('الكاميرون', '#007A5E', flagEmoji: '🇨🇲'),
    OfficialTeamData('غانا', '#CE1126', flagEmoji: '🇬🇭'),
    OfficialTeamData('ساحل العاج', '#F77F00', flagEmoji: '🇨🇮'),
    OfficialTeamData('مالي', '#14B53A', flagEmoji: '🇲🇱'),
    OfficialTeamData('جنوب إفريقيا', '#007A4D', flagEmoji: '🇿🇦'),
    OfficialTeamData('كينيا', '#BB0000', flagEmoji: '🇰🇪'),
  ];

  // 🌍 كأس أمم أوروبا
  static const List<OfficialTeamData> europeCupNations = [
    OfficialTeamData('فرنسا', '#0055A4', flagEmoji: '🇫🇷'),
    OfficialTeamData('ألمانيا', '#1C1C1C', flagEmoji: '🇩🇪'),
    OfficialTeamData('إسبانيا', '#C60B1E', flagEmoji: '🇪🇸'),
    OfficialTeamData('إنجلترا', '#CF081F', flagEmoji: '🏴󠁧󠁢󠁥󠁮󠁧󠁿'),
    OfficialTeamData('البرتغال', '#046A38', flagEmoji: '🇵🇹'),
    OfficialTeamData('هولندا', '#FF6600', flagEmoji: '🇳🇱'),
    OfficialTeamData('بلجيكا', '#ED2939', flagEmoji: '🇧🇪'),
    OfficialTeamData('إيطاليا', '#0066CC', flagEmoji: '🇮🇹'),
    OfficialTeamData('كرواتيا', '#FF0000', flagEmoji: '🇭🇷'),
    OfficialTeamData('سويسرا', '#FF0000', flagEmoji: '🇨🇭'),
    OfficialTeamData('الدنمارك', '#C60C30', flagEmoji: '🇩🇰'),
    OfficialTeamData('بولندا', '#DC143C', flagEmoji: '🇵🇱'),
  ];

  // 🌍 كوبا أمريكا
  static const List<OfficialTeamData> copaAmericaNations = [
    OfficialTeamData('البرازيل', '#FFDF00', flagEmoji: '🇧🇷'),
    OfficialTeamData('الأرجنتين', '#75AADB', flagEmoji: '🇦🇷'),
    OfficialTeamData('كولومبيا', '#FCD116', flagEmoji: '🇨🇴'),
    OfficialTeamData('الأوروغواي', '#7CB9E8', flagEmoji: '🇺🇾'),
    OfficialTeamData('تشيلي', '#D52B1E', flagEmoji: '🇨🇱'),
    OfficialTeamData('الإكوادور', '#FFD100', flagEmoji: '🇪🇨'),
    OfficialTeamData('بيرو', '#D91023', flagEmoji: '🇵🇪'),
    OfficialTeamData('باراغواي', '#D52B1E', flagEmoji: '🇵🇾'),
    OfficialTeamData('بوليفيا', '#D52B1E', flagEmoji: '🇧🇴'),
    OfficialTeamData('فنزويلا', '#FFCC00', flagEmoji: '🇻🇪'),
  ];

  // 🏆 الدوري الإسباني
  static const List<OfficialTeamData> laLigaClubs = [
    OfficialTeamData('برشلونة', '#A50044', shortCode: 'BAR', secondaryColorHex: '#004D98'),
    OfficialTeamData('ريال مدريد', '#FEBE10', shortCode: 'RMA', secondaryColorHex: '#00529F'),
    OfficialTeamData('أتلتيكو مدريد', '#CB3524', shortCode: 'ATM', secondaryColorHex: '#262E62'),
    OfficialTeamData('إشبيلية', '#D2001C', shortCode: 'SEV', secondaryColorHex: '#FFFFFF'),
    OfficialTeamData('فالنسيا', '#F68A21', shortCode: 'VAL', secondaryColorHex: '#FFFFFF'),
    OfficialTeamData('ريال سوسيداد', '#0067B1', shortCode: 'RSO', secondaryColorHex: '#003399'),
    OfficialTeamData('فياريال', '#FFE667', shortCode: 'VIL', secondaryColorHex: '#005187'),
    OfficialTeamData('أتلتيك بيلباو', '#EE2523', shortCode: 'ATH', secondaryColorHex: '#FFFFFF'),
    OfficialTeamData('ريال بيتيس', '#00954C', shortCode: 'BET', secondaryColorHex: '#00954C'),
    OfficialTeamData('خيتافي', '#005CA9', shortCode: 'GET', secondaryColorHex: '#FFFFFF'),
    OfficialTeamData('أوساسونا', '#D2001C', shortCode: 'OSA', secondaryColorHex: '#0A2C6D'),
    OfficialTeamData('سيلتا فيغو', '#8AC3EE', shortCode: 'CEL', secondaryColorHex: '#FFFFFF'),
    OfficialTeamData('رايو فاليكانو', '#E2231A', shortCode: 'RAY', secondaryColorHex: '#FFFFFF'),
    OfficialTeamData('مايوركا', '#E20613', shortCode: 'MLL', secondaryColorHex: '#FA1C1C'),
    OfficialTeamData('جيرونا', '#CB3524', shortCode: 'GIR', secondaryColorHex: '#FFFFFF'),
    OfficialTeamData('ألافيس', '#0F47AF', shortCode: 'ALA', secondaryColorHex: '#0F47AF'),
    OfficialTeamData('إلتشي', '#005CA9', shortCode: 'ELC', secondaryColorHex: '#00A650'),
    OfficialTeamData('ليفانتي', '#0F47AF', shortCode: 'LEV', secondaryColorHex: '#B2071D'),
    OfficialTeamData('إسبانيول', '#0F47AF', shortCode: 'ESP', secondaryColorHex: '#FFFFFF'),
    OfficialTeamData('فالد هيبد', '#F7941D', shortCode: 'VLD', secondaryColorHex: '#663399'),
  ];

  // 🏆 الدوري الإنجليزي
  static const List<OfficialTeamData> premierLeagueClubs = [
    OfficialTeamData('مانشستر سيتي', '#6CABDD', shortCode: 'MCI', secondaryColorHex: '#1C2C5B'),
    OfficialTeamData('ليفربول', '#C8102E', shortCode: 'LIV', secondaryColorHex: '#F6EB61'),
    OfficialTeamData('آرسنال', '#EF0107', shortCode: 'ARS', secondaryColorHex: '#FFFFFF'),
    OfficialTeamData('تشيلسي', '#034694', shortCode: 'CHE', secondaryColorHex: '#FFFFFF'),
    OfficialTeamData('مانشستر يونايتد', '#DA291C', shortCode: 'MUN', secondaryColorHex: '#FBE122'),
    OfficialTeamData('توتنهام', '#132257', shortCode: 'TOT', secondaryColorHex: '#FFFFFF'),
    OfficialTeamData('نيوكاسل يونايتد', '#241F20', shortCode: 'NEW', secondaryColorHex: '#FFFFFF'),
    OfficialTeamData('استون فيلا', '#670E36', shortCode: 'AVL', secondaryColorHex: '#95BFE5'),
    OfficialTeamData('برايتون', '#0057B8', shortCode: 'BHA', secondaryColorHex: '#FFCD00'),
    OfficialTeamData('وست هام', '#7A263A', shortCode: 'WHU', secondaryColorHex: '#1BB1E7'),
    OfficialTeamData('وولفرهامبتون', '#FDB913', shortCode: 'WOL', secondaryColorHex: '#231F20'),
    OfficialTeamData('كريستال بالاس', '#1B458F', shortCode: 'CRY', secondaryColorHex: '#C4122E'),
    OfficialTeamData('فولهام', '#FFFFFF', shortCode: 'FUL', secondaryColorHex: '#000000'),
    OfficialTeamData('برينتفورد', '#E30613', shortCode: 'BRE', secondaryColorHex: '#FFDB00'),
    OfficialTeamData('إيفرتون', '#003399', shortCode: 'EVE', secondaryColorHex: '#FFFFFF'),
    OfficialTeamData('ليستر سيتي', '#003090', shortCode: 'LEI', secondaryColorHex: '#FDBE11'),
    OfficialTeamData('ساوثهامبتون', '#D71920', shortCode: 'SOU', secondaryColorHex: '#FFFFFF'),
    OfficialTeamData('ايبسويتش تاون', '#0044A9', shortCode: 'IPS', secondaryColorHex: '#FFFFFF'),
    OfficialTeamData('بورنموث', '#DA291C', shortCode: 'BOU', secondaryColorHex: '#000000'),
    OfficialTeamData('نوتنغهام فورست', '#DD0000', shortCode: 'NFO', secondaryColorHex: '#FFFFFF'),
  ];

  // 🏆 الدوري الإيطالي
  static const List<OfficialTeamData> serieAClubs = [
    OfficialTeamData('يوفنتوس', '#000000', shortCode: 'JUV', secondaryColorHex: '#FFFFFF'),
    OfficialTeamData('إنتر ميلان', '#0068A8', shortCode: 'INT', secondaryColorHex: '#010E80'),
    OfficialTeamData('ميلان', '#FB090B', shortCode: 'ACM', secondaryColorHex: '#FB090B'),
    OfficialTeamData('نابولي', '#12A0D7', shortCode: 'NAP', secondaryColorHex: '#12A0D7'),
    OfficialTeamData('روما', '#8E1F2F', shortCode: 'ROM', secondaryColorHex: '#F0BC42'),
    OfficialTeamData('لاتسيو', '#87D8F7', shortCode: 'LAZ', secondaryColorHex: '#FFFFFF'),
    OfficialTeamData('أتالانتا', '#1E71B8', shortCode: 'ATA', secondaryColorHex: '#000000'),
    OfficialTeamData('فيورنتينا', '#57267A', shortCode: 'FIO', secondaryColorHex: '#FFFFFF'),
    OfficialTeamData('بولونيا', '#8C0000', shortCode: 'BOL', secondaryColorHex: '#8C0000'),
    OfficialTeamData('توري نو', '#8B1E3F', shortCode: 'TOR', secondaryColorHex: '#8B1E3F'),
    OfficialTeamData('أودينيزي', '#000000', shortCode: 'UDI', secondaryColorHex: '#FFFFFF'),
    OfficialTeamData('ساسولو', '#00A650', shortCode: 'SAS', secondaryColorHex: '#000000'),
    OfficialTeamData('إمبولي', '#005CA9', shortCode: 'EMP', secondaryColorHex: '#005CA9'),
    OfficialTeamData('كالياري', '#00317F', shortCode: 'CAG', secondaryColorHex: '#B71234'),
    OfficialTeamData('فيرونا', '#FFCC00', shortCode: 'VER', secondaryColorHex: '#FFCC00'),
    OfficialTeamData('جنوى', '#0A2240', shortCode: 'GEN', secondaryColorHex: '#B71234'),
    OfficialTeamData('ليتشي', '#FFD500', shortCode: 'LEC', secondaryColorHex: '#FFD500'),
    OfficialTeamData('موناتزا', '#D0021B', shortCode: 'MON', secondaryColorHex: '#D0021B'),
    OfficialTeamData('بارما', '#FFDE00', shortCode: 'PAR', secondaryColorHex: '#00327C'),
    OfficialTeamData('كومو', '#003D7C', shortCode: 'COM', secondaryColorHex: '#003D7C'),
  ];

  // 🏆 الدوري الألماني
  static const List<OfficialTeamData> bundesligaClubs = [
    OfficialTeamData('بايرن ميونخ', '#DC052D', shortCode: 'BAY', secondaryColorHex: '#0066B2'),
    OfficialTeamData('بوروسيا دورتموند', '#FDE100', shortCode: 'BVB', secondaryColorHex: '#000000'),
    OfficialTeamData('لايبزيغ', '#DD0741', shortCode: 'RBL', secondaryColorHex: '#FFFFFF'),
    OfficialTeamData('باير ليفركوزن', '#E32219', shortCode: 'B04', secondaryColorHex: '#000000'),
    OfficialTeamData('اونيون برلين', '#EB1923', shortCode: 'FCU', secondaryColorHex: '#EB1923'),
    OfficialTeamData('فرايبورغ', '#000000', shortCode: 'SCF', secondaryColorHex: '#FFFFFF'),
    OfficialTeamData('فولفسبورغ', '#65B32E', shortCode: 'WOB', secondaryColorHex: '#FFFFFF'),
    OfficialTeamData('آينتراخت فرانكفورت', '#E1000F', shortCode: 'SGE', secondaryColorHex: '#000000'),
    OfficialTeamData('بوروسيا مونشنغلادباخ', '#000000', shortCode: 'BMG', secondaryColorHex: '#FFFFFF'),
    OfficialTeamData('هوفنهايم', '#1961B5', shortCode: 'TSG', secondaryColorHex: '#FFFFFF'),
    OfficialTeamData('ماينتس 05', '#C7093D', shortCode: 'M05', secondaryColorHex: '#FFFFFF'),
    OfficialTeamData('فيردر بريمن', '#1A9E46', shortCode: 'SVW', secondaryColorHex: '#FFFFFF'),
    OfficialTeamData('اوغسبورغ', '#BA3733', shortCode: 'FCA', secondaryColorHex: '#FFFFFF'),
    OfficialTeamData('اشتوتغارت', '#DA151B', shortCode: 'VFB', secondaryColorHex: '#FFFFFF'),
    OfficialTeamData('بوخوم', '#005CA9', shortCode: 'BOC', secondaryColorHex: '#FFFFFF'),
    OfficialTeamData('هايدنهايم', '#DA151B', shortCode: 'FCH', secondaryColorHex: '#003DA5'),
    OfficialTeamData('سانت باولي', '#5B3625', shortCode: 'STP', secondaryColorHex: '#8B4513'),
    OfficialTeamData('هولشتاين كيل', '#005CA9', shortCode: 'KIE', secondaryColorHex: '#FFFFFF'),
  ];

  // 🏆 الدوري الفرنسي
  static const List<OfficialTeamData> ligue1Clubs = [
    OfficialTeamData('باريس سان جيرمان', '#004170', shortCode: 'PSG', secondaryColorHex: '#DA291C'),
    OfficialTeamData('موناكو', '#E4022D', shortCode: 'ASM', secondaryColorHex: '#FFFFFF'),
    OfficialTeamData('مارسيليا', '#2FAEE0', shortCode: 'MAR', secondaryColorHex: '#FFFFFF'),
    OfficialTeamData('ليل', '#E2001A', shortCode: 'LIL', secondaryColorHex: '#E2001A'),
    OfficialTeamData('ليون', '#004A9C', shortCode: 'LYO', secondaryColorHex: '#FFFFFF'),
    OfficialTeamData('نيس', '#E2011A', shortCode: 'NIC', secondaryColorHex: '#000000'),
    OfficialTeamData('رين', '#E2011A', shortCode: 'REN', secondaryColorHex: '#000000'),
    OfficialTeamData('لانس', '#FFD200', shortCode: 'RCL', secondaryColorHex: '#FFD200'),
    OfficialTeamData('ستراسبورغ', '#0055A4', shortCode: 'RCS', secondaryColorHex: '#0055A4'),
    OfficialTeamData('نانت', '#FFD200', shortCode: 'FCN', secondaryColorHex: '#FFD200'),
    OfficialTeamData('تولوز', '#6A0DAD', shortCode: 'TFC', secondaryColorHex: '#6A0DAD'),
    OfficialTeamData('رانس', '#E2011A', shortCode: 'SDR', secondaryColorHex: '#E2011A'),
    OfficialTeamData('بريست', '#E2011A', shortCode: 'BRS', secondaryColorHex: '#E2011A'),
    OfficialTeamData('مونبلييه', '#F58220', shortCode: 'MTP', secondaryColorHex: '#F58220'),
    OfficialTeamData('لوهافر', '#0055A4', shortCode: 'LEH', secondaryColorHex: '#0055A4'),
    OfficialTeamData('أنجيه', '#000000', shortCode: 'ANG', secondaryColorHex: '#000000'),
    OfficialTeamData('أوكسير', '#0055A4', shortCode: 'AUX', secondaryColorHex: '#0055A4'),
    OfficialTeamData('سانت إتيان', '#3AAA35', shortCode: 'STE', secondaryColorHex: '#3AAA35'),
  ];

  /// دوري أبطال أوروبا (القديم والجديد) — نفس مجموعة الأندية الأوروبية الكبرى
  static List<OfficialTeamData> get uclClubs => [
        ...laLigaClubs.take(4),
        ...premierLeagueClubs.take(5),
        ...serieAClubs.take(4),
        ...bundesligaClubs.take(4),
        ...ligue1Clubs.take(2),
        const OfficialTeamData('بورتو', '#003c78', shortCode: 'POR', secondaryColorHex: '#003c78'),
        const OfficialTeamData('بنفيكا', '#E30613', shortCode: 'BEN', secondaryColorHex: '#000000'),
        const OfficialTeamData('سبورتينغ لشبونة', '#00944D', shortCode: 'SCP', secondaryColorHex: '#FFFFFF'),
        const OfficialTeamData('أياكس', '#D2122E', shortCode: 'AJA', secondaryColorHex: '#FFFFFF'),
        const OfficialTeamData('بي إس في أيندهوفن', '#ED1C24', shortCode: 'PSV', secondaryColorHex: '#FFFFFF'),
        const OfficialTeamData('سيلتيك', '#018749', shortCode: 'CTC', secondaryColorHex: '#FFFFFF'),
        const OfficialTeamData('غلطة سراي', '#A6192E', shortCode: 'GAL', secondaryColorHex: '#FDB913'),
        const OfficialTeamData('شاختار دونيتسك', '#F58220', shortCode: 'SHA', secondaryColorHex: '#F58220'),
        const OfficialTeamData('سالزبورغ', '#D4022A', shortCode: 'RBS', secondaryColorHex: '#FFFFFF'),
        const OfficialTeamData('يونغ بويز', '#FFD100', shortCode: 'YNB', secondaryColorHex: '#000000'),
      ];

  /// يُرجع قائمة الفرق/المنتخبات الرسمية المرتبطة بنوع بطولة معيّن
  static List<OfficialTeamData> teamsFor(TournamentType type) {
    switch (type) {
      case TournamentType.worldCup:
        return worldCupNations;
      case TournamentType.africaCup:
        return africaCupNations;
      case TournamentType.europeCup:
        return europeCupNations;
      case TournamentType.copaAmerica:
        return copaAmericaNations;
      case TournamentType.uclOldFormat:
      case TournamentType.uclNewFormat:
        return uclClubs;
      case TournamentType.laLiga:
        return laLigaClubs;
      case TournamentType.premierLeague:
        return premierLeagueClubs;
      case TournamentType.serieA:
        return serieAClubs;
      case TournamentType.bundesliga:
        return bundesligaClubs;
      case TournamentType.ligue1:
        return ligue1Clubs;
      case TournamentType.customLeague:
      case TournamentType.customCup:
      case TournamentType.customGroupsKnockout:
        return [];
    }
  }

  /// كل الفرق مجمّعة حسب الفئة — تُستخدم في نافذة اختيار شعار اللاعب (الفصل 2.5)
  static Map<String, List<OfficialTeamData>> get allByCategory => {
        'المنتخبات (كأس العالم)': worldCupNations,
        'الدوري الإسباني': laLigaClubs,
        'الدوري الإنجليزي': premierLeagueClubs,
        'الدوري الإيطالي': serieAClubs,
        'الدوري الألماني': bundesligaClubs,
        'الدوري الفرنسي': ligue1Clubs,
      };
}
