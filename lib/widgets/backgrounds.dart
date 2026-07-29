import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// خلفية زخرفية خفيفة تحاكي أضواء الملعب/الاستوديو الموجودة في تصميم
/// eFootball المرجعي: كتلتا توهّج قطريتان + خطوط مائلة باهتة جدًا فوق
/// الخلفية الداكنة الأساسية. مصمَّمة لتكون خلف المحتوى (خفيفة جدًا الشدّة
/// حتى لا تشتّت القراءة)، مع نبض بطيء جدًا لكتلة توهّج واحدة فقط.
class StadiumBackdrop extends StatefulWidget {
  final Widget child;
  final Color glowColor;
  final Color glowColorSecondary;

  const StadiumBackdrop({
    super.key,
    required this.child,
    this.glowColor = AppTheme.accentBlue,
    this.glowColorSecondary = AppTheme.accentGold,
  });

  @override
  State<StadiumBackdrop> createState() => _StadiumBackdropState();
}

class _StadiumBackdropState extends State<StadiumBackdrop> with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(seconds: 6))..repeat(reverse: true);
  late final Animation<double> _opacity =
      Tween<double>(begin: 0.16, end: 0.28).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Container(color: AppTheme.bg(context)),
        // كتلة توهّج علوية-يمنى (زرقاء) — نابضة بلطف شديد
        Positioned(
          top: -120,
          right: -80,
          child: AnimatedBuilder(
            animation: _opacity,
            builder: (context, _) => _GlowBlob(color: widget.glowColor, opacity: _opacity.value, size: 280),
          ),
        ),
        // كتلة توهّج سفلية-يسرى (ذهبية) — ثابتة الشدّة
        const Positioned(
          bottom: -100,
          left: -100,
          child: _GlowBlob(color: AppTheme.accentGold, opacity: 0.10, size: 260),
        ),
        // خطوط مائلة باهتة جدًا لإيحاء أضواء الملعب
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(painter: _DiagonalStreaksPainter()),
          ),
        ),
        widget.child,
      ],
    );
  }
}

class _GlowBlob extends StatelessWidget {
  final Color color;
  final double opacity;
  final double size;
  const _GlowBlob({required this.color, required this.opacity, required this.size});

  @override
  Widget build(BuildContext context) {
    return ImageFiltered(
      imageFilter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color.withValues(alpha: opacity)),
      ),
    );
  }
}

class _DiagonalStreaksPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = AppTheme.accentBlue.withValues(alpha: 0.05);

    const gap = 46.0;
    final diagonal = size.width + size.height;
    for (double x = -size.height; x < diagonal; x += gap) {
      canvas.drawLine(Offset(x, 0), Offset(x + size.height, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// غلاف [Scaffold] جاهز بالخلفية الزخرفية أعلاه — يُستخدم في الشاشات
/// الرئيسية (البطولات، اللاعبون، قاعة الشرف، الإعدادات، المعالج...) بدل
/// [Scaffold] العادي للحصول على نفس الجو البصري في كل التطبيق.
class GameScaffold extends StatelessWidget {
  final PreferredSizeWidget? appBar;
  final Widget body;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final bool extendBody;

  const GameScaffold({
    super.key,
    this.appBar,
    required this.body,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.extendBody = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: extendBody,
      appBar: appBar,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
      body: StadiumBackdrop(child: body),
    );
  }
}
