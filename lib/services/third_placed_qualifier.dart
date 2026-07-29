import '../models/standing_entry.dart';

/// خوارزمية تأهيل "أفضل أصحاب المركز الثالث" — تُستخدم في بطولات مثل كأس
/// أمم أفريقيا وكأس أمم أوروبا حيث لا يتأهل فقط الأول والثاني من كل مجموعة،
/// بل أيضًا عدد محدد من أفضل الفرق التي احتلت المركز الثالث عبر كل المجموعات
/// مجتمعة (الفصل 7.8 / 7.15). مصمَّمة لتكون عامة وقابلة لإعادة الاستخدام في
/// أي بطولة مستقبلية تعتمد نفس الفكرة، بصرف النظر عن عدد المجموعات.
class ThirdPlacedQualifier {
  /// يقارن فرق المركز الثالث ببعضها البعض بنفس معايير كسر التعادل المستخدمة
  /// داخل المجموعة الواحدة (النقاط ← فارق الأهداف ← الأهداف المسجَّلة)،
  /// ويعيد أفضل [count] معرّف فريق مرتّبين من الأفضل للأسوأ.
  static List<String> rankAndTake({
    required Map<String, StandingEntry> thirdPlacedByTeamId,
    required int count,
  }) {
    final ids = thirdPlacedByTeamId.keys.toList()
      ..sort((a, b) {
        final ea = thirdPlacedByTeamId[a]!;
        final eb = thirdPlacedByTeamId[b]!;
        if (eb.points != ea.points) return eb.points.compareTo(ea.points);
        if (eb.goalDifference != ea.goalDifference) {
          return eb.goalDifference.compareTo(ea.goalDifference);
        }
        if (eb.goalsFor != ea.goalsFor) return eb.goalsFor.compareTo(ea.goalsFor);
        // تعادل تام في كل المعايير: يُفضَّل استخدام قرعة يدوية من المنظّم؛
        // نحافظ هنا على ترتيب مستقر (Stable) بدل تغيير عشوائي في كل استدعاء.
        return 0;
      });
    return ids.take(count).toList();
  }
}
