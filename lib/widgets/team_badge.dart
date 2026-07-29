import 'dart:io';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// شعار بصري دائري موحّد يُستخدم في كل أنحاء التطبيق. أولوية العرض:
/// 1. صورة شخصية حقيقية (photoPath) — مثلاً صورة اختارها المستخدم من الهاتف.
/// 2. صورة من مكتبة أصول التطبيق (assetPath).
/// 3. علم الدولة الحقيقي (flagEmoji) — للمنتخبات، بدون أي اعتماد على الإنترنت
///    (يُرسم بواسطة خط الرموز التعبيرية في نظام التشغيل نفسه).
/// 4. شارة نادٍ باختصار 3 أحرف بنمط eFootball / EA FC (shortCode) بلون
///    النادي الأساسي وإطار بلونه الثانوي.
/// 5. شعار مولّد بأول حرفين من الاسم (اللاعبون والفرق العامة/المخصصة).
class TeamBadge extends StatelessWidget {
  final String name;
  final String? colorHex;
  final double size;
  final String? assetPath; // شعار من مكتبة التطبيق
  final String? photoPath; // صورة شخصية اختارها المستخدم من الهاتف
  final String? flagEmoji; // علم دولة حقيقي (للمنتخبات)
  final String? shortCode; // اختصار 3 أحرف (للأندية)
  final String? secondaryColorHex; // لون إطار شارة النادي

  const TeamBadge({
    super.key,
    required this.name,
    this.colorHex,
    this.size = 48,
    this.assetPath,
    this.photoPath,
    this.flagEmoji,
    this.shortCode,
    this.secondaryColorHex,
  });

  String get _initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) {
      final p = parts.first;
      return p.length <= 2 ? p : p.substring(0, 2);
    }
    final a = parts[0].isNotEmpty ? parts[0].substring(0, 1) : '';
    final b = parts[1].isNotEmpty ? parts[1].substring(0, 1) : '';
    return '$a$b';
  }

  @override
  Widget build(BuildContext context) {
    if (photoPath != null && photoPath!.isNotEmpty) {
      return ClipOval(
        child: Image.file(
          File(photoPath!),
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _fallbackBadge(context),
        ),
      );
    }
    if (assetPath != null && assetPath!.startsWith('assets/')) {
      return ClipOval(
        child: Image.asset(
          assetPath!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _fallbackBadge(context),
        ),
      );
    }
    return _fallbackBadge(context);
  }

  /// يختار أفضل تمثيل متاح: علم حقيقي، ثم شارة نادٍ بثلاثة أحرف، ثم شعار مولّد
  Widget _fallbackBadge(BuildContext context) {
    if (flagEmoji != null && flagEmoji!.isNotEmpty) return _flagBadge(context);
    if (shortCode != null && shortCode!.isNotEmpty) return _clubBadge();
    return _generatedBadge();
  }

  /// شارة علم: دائرة داكنة محايدة يتوسطها العلم بحجم كبير + إطار مضيء
  /// بلون البطولة/الفريق المخصص (لا يعتمد على أي صورة، آمن بدون إنترنت).
  Widget _flagBadge(BuildContext context) {
    final ring = AppTheme.colorFromHex(colorHex);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppTheme.isDark(context) ? AppTheme.surfaceDarkAlt : const Color(0xFFEFF2F8),
        border: Border.all(color: ring, width: size * 0.035),
        boxShadow: [BoxShadow(color: ring.withValues(alpha: 0.35), blurRadius: size * 0.12, spreadRadius: 0.5)],
      ),
      alignment: Alignment.center,
      child: Text(
        flagEmoji!,
        style: TextStyle(fontSize: size * 0.52),
        textAlign: TextAlign.center,
      ),
    );
  }

  /// شارة نادٍ: اختصار 3 أحرف أبيض على خلفية اللون الأساسي، بإطار خارجي
  /// بلون النادي الثانوي — بنفس روح لوحات نتائج eFootball / EA Sports FC.
  Widget _clubBadge() {
    final primary = AppTheme.colorFromHex(colorHex);
    final secondary = secondaryColorHex != null ? AppTheme.colorFromHex(secondaryColorHex) : Colors.white;
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.06),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: secondary.withValues(alpha: 0.9),
        boxShadow: [BoxShadow(color: primary.withValues(alpha: 0.4), blurRadius: size * 0.12, spreadRadius: 0.5)],
      ),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: [primary, primary.withValues(alpha: 0.75)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          shortCode!.toUpperCase(),
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontSize: size * 0.28,
            letterSpacing: -0.5,
          ),
        ),
      ),
    );
  }

  Widget _generatedBadge() {
    final color = AppTheme.colorFromHex(colorHex);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [color, color.withValues(alpha: 0.7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.35),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        _initials,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: size * 0.35,
        ),
      ),
    );
  }
}
