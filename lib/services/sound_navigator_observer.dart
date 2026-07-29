import 'package:flutter/material.dart';
import '../services/sound_service.dart';

/// يشغّل صوت تنقّل خفيف تلقائيًا عند الانتقال بين الشاشات الكاملة (وليس
/// النوافذ المنبثقة أو القوائم السفلية، لتفادي تكرار الصوت مع نقرة الزر
/// التي فتحتها أصلًا). يُسجَّل مرة واحدة على MaterialApp فيعمل في كل
/// أنحاء التطبيق دون الحاجة لتعديل كل شاشة على حدة.
class SoundNavigatorObserver extends NavigatorObserver {
  bool _isFullScreenRoute(Route<dynamic>? route) => route is PageRoute;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (_isFullScreenRoute(route) && previousRoute != null) {
      SoundService.instance.navigate();
    }
    super.didPush(route, previousRoute);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (_isFullScreenRoute(route) && previousRoute != null) {
      SoundService.instance.navigate();
    }
    super.didPop(route, previousRoute);
  }
}
