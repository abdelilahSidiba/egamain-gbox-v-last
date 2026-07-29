import 'package:flutter/foundation.dart';
import '../../models/enums.dart';
import '../../models/player.dart';
import '../../models/tournament.dart';
import '../../models/tournament_rules.dart';

/// فتحة فريق واحدة داخل خطوة توزيع الفرق (الفصل 3.9)
/// فريق واحد بالضبط لكل لاعب دائمًا — لا يوجد لاعب يتحكم بأكثر من فريق.
class TeamSlot {
  final String playerId;
  final String playerName;
  final String? playerColorHex;
  String teamName;
  String teamColorHex;
  String? flagEmoji;
  String? shortCode;
  String? secondaryColorHex;

  TeamSlot({
    required this.playerId,
    required this.playerName,
    this.playerColorHex,
    required this.teamName,
    required this.teamColorHex,
    this.flagEmoji,
    this.shortCode,
    this.secondaryColorHex,
  });
}

/// حالة معالج إنشاء البطولة (الفصل 3 بالكامل) — تُشارك بين الخطوات الست
/// عبر ChangeNotifierProvider محصور بنطاق شاشة المعالج فقط.
class WizardState extends ChangeNotifier {
  // ------- الخطوة 1: نوع البطولة -------
  TournamentType? selectedType;
  int? customTeamCount; // للبطولات المخصصة فقط

  bool get isCustomType =>
      selectedType == TournamentType.customLeague ||
      selectedType == TournamentType.customCup ||
      selectedType == TournamentType.customGroupsKnockout;

  /// الحد الأقصى لعدد الفرق المتاحة في مكتبة هذا النوع (بطولات رسمية فقط) —
  /// يُستخدم فقط للتحقق من عدم اختيار لاعبين أكثر من حجم المكتبة المتاحة.
  int? get maxAvailableTeams =>
      isCustomType ? null : (selectedType == null ? null : Tournament.officialTeamCount(selectedType!));

  /// عدد الفرق الفعلي = عدد اللاعبين المختارين دائمًا للبطولات الرسمية
  /// (فريق واحد لكل لاعب، بدون أي استثناء)، أو العدد الذي حدده المنظم
  /// للبطولات المخصصة (يُشترط اختيار نفس عدد اللاعبين بالضبط).
  int? get requiredTeamCount =>
      isCustomType ? customTeamCount : (selectedPlayers.isEmpty ? null : selectedPlayers.length);

  void selectType(TournamentType type) {
    selectedType = type;
    name = Tournament.defaultNameFor(type);
    primaryColorHex = Tournament.defaultColorFor(type);
    rules = TournamentRules.officialFor(type);
    if (isCustomType) {
      customTeamCount ??= 4;
    }
    notifyListeners();
  }

  void setCustomTeamCount(int count) {
    customTeamCount = count;
    notifyListeners();
  }

  // ------- الخطوة 2: المعلومات -------
  String name = '';
  String primaryColorHex = '#1565C0';
  DateTime? tournamentDate;
  String? notes;
  String? logoImagePath; // صورة شعار مخصصة يختارها المنظم من الهاتف

  void updateInfo({String? name, DateTime? date, String? notes}) {
    if (name != null) this.name = name;
    if (date != null) tournamentDate = date;
    if (notes != null) this.notes = notes;
    notifyListeners();
  }

  void setLogoImage(String? path) {
    logoImagePath = path;
    notifyListeners();
  }

  // ------- الخطوة 3: اللاعبون -------
  final List<Player> selectedPlayers = [];

  bool isPlayerSelected(Player p) => selectedPlayers.any((sp) => sp.id == p.id);

  void togglePlayer(Player p) {
    if (isPlayerSelected(p)) {
      selectedPlayers.removeWhere((sp) => sp.id == p.id);
    } else {
      selectedPlayers.add(p);
    }
    notifyListeners();
  }

  /// تحديد/إلغاء تحديد كل اللاعبين المعروضين دفعة واحدة (نفس الزر يبدّل الحالتين)
  void toggleSelectAll(List<Player> visiblePlayers) {
    final allSelected = visiblePlayers.isNotEmpty &&
        visiblePlayers.every((p) => isPlayerSelected(p));
    if (allSelected) {
      selectedPlayers.removeWhere((sp) => visiblePlayers.any((p) => p.id == sp.id));
    } else {
      for (final p in visiblePlayers) {
        if (!isPlayerSelected(p)) selectedPlayers.add(p);
      }
    }
    notifyListeners();
  }

  // ------- الخطوة 4: توزيع الفرق -------
  List<TeamSlot> teamSlots = [];
  bool drawConfirmed = false;
  bool manualAssignmentMode = false; // false = توزيع عشوائي، true = توزيع يدوي

  void setAssignmentMode(bool manual) {
    manualAssignmentMode = manual;
    notifyListeners();
  }

  void setTeamSlots(List<TeamSlot> slots) {
    teamSlots = slots;
    notifyListeners();
  }

  void confirmDraw() {
    drawConfirmed = true;
    notifyListeners();
  }

  // ------- الخطوة 5: القوانين -------
  TournamentRules rules = TournamentRules();

  void updateRules(TournamentRules newRules) {
    rules = newRules;
    notifyListeners();
  }

  RulesLevel get rulesLevel {
    if (selectedType == null) return RulesLevel.official;
    final official = TournamentRules.officialFor(selectedType!);
    return rules.computeLevel(official);
  }

  // ------- التحقق من إمكانية الانتقال بين الخطوات -------
  bool canProceedFromStep(int step) {
    switch (step) {
      case 0:
        return selectedType != null;
      case 1:
        return name.trim().isNotEmpty && (!isCustomType || (customTeamCount ?? 0) >= 2);
      case 2:
        if (isCustomType) {
          return selectedPlayers.length == (customTeamCount ?? 0);
        }
        if (selectedType == TournamentType.uclNewFormat) {
          final n = selectedPlayers.length;
          if (n < 16 || n > 36 || n.isOdd) return false; // نظام Swiss: عدد زوجي بين 16 و36
        }
        return selectedPlayers.length >= 2 &&
            (maxAvailableTeams == null || selectedPlayers.length <= maxAvailableTeams!);
      case 3:
        return drawConfirmed && teamSlots.isNotEmpty;
      case 4:
        return true; // القوانين دائمًا لها قيم افتراضية صالحة
      default:
        return true;
    }
  }

  void reset() {
    selectedType = null;
    customTeamCount = null;
    name = '';
    primaryColorHex = '#1565C0';
    tournamentDate = null;
    notes = null;
    logoImagePath = null;
    selectedPlayers.clear();
    teamSlots = [];
    drawConfirmed = false;
    manualAssignmentMode = false;
    rules = TournamentRules();
    notifyListeners();
  }
}
