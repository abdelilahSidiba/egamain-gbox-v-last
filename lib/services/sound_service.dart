import 'package:audioplayers/audioplayers.dart';

/// خدمة أصوات واجهة المستخدم — نقرة زر خفيفة، تنقّل بين الشاشات، ونغمة نجاح
/// قصيرة (حفظ نتيجة، اعتماد قرعة...). تحترم مفتاح "🔊 الأصوات" في الإعدادات،
/// ولا تتوقف عن العمل أبدًا حتى لو فشل التشغيل لأي سبب (صوت اختياري وليس
/// حرجًا لعمل التطبيق).
class SoundService {
  SoundService._();
  static final SoundService instance = SoundService._();

  bool enabled = true;

  AudioPlayer? _player;

  AudioPlayer _ensurePlayer() {
    final p = _player ??= AudioPlayer()..setPlayerMode(PlayerMode.lowLatency);
    return p;
  }

  Future<void> _play(String fileName, {double volume = 0.5}) async {
    if (!enabled) return;
    try {
      final player = _ensurePlayer();
      await player.play(AssetSource('sounds/$fileName'), volume: volume);
    } catch (_) {
      // نتجاهل أي خطأ صوتي بصمت — لا يجب أن يعطّل الصوت أي وظيفة أخرى
    }
  }

  /// نقرة خفيفة عند الضغط على أي زر أو بطاقة تفاعلية
  Future<void> tap() => _play('tap.wav', volume: 0.35);

  /// عند الانتقال بين الشاشات أو تبويبات التطبيق
  Future<void> navigate() => _play('nav.wav', volume: 0.32);

  /// عند نجاح إجراء مهم (حفظ نتيجة، اعتماد قرعة، إنشاء بطولة...)
  Future<void> success() => _play('success.wav', volume: 0.45);
}
