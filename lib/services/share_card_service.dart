import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// خدمة "مولّد الصور الاحترافية" (Share Cards) — تلتقط أي تصميم Flutter
/// مخصَّص وتحوّله إلى صورة PNG عالية الدقة قابلة للحفظ أو المشاركة، دون أي
/// اعتماد على لقطة شاشة عادية (الفصل 11). يستخدم فقط أدوات Flutter القياسية
/// (RepaintBoundary) لالتقاط الصورة، ومكتبة gal لحفظها في معرض الصور.
class ShareCardService {
  ShareCardService._();

  /// يلتقط [card] كصورة PNG بعرض ثابت [width] منطقي، بجودة [pixelRatio]
  /// (القيمة الافتراضية 3× تعطي دقة عالية مناسبة لواتساب/إنستغرام دون فقدان
  /// جودة ملحوظ). يُدرَج التصميم مؤقتًا خارج حدود الشاشة عبر Overlay فلا
  /// يراه المستخدم إطلاقًا أثناء التوليد.
  static Future<Uint8List> captureWidget(
    BuildContext context, {
    required Widget card,
    double width = 1080,
    double pixelRatio = 2.0,
  }) async {
    final overlayState = Overlay.of(context, rootOverlay: true);
    final boundaryKey = GlobalKey();
    late OverlayEntry entry;
    final completer = Completer<void>();

    entry = OverlayEntry(
      builder: (context) => Positioned(
        left: width * -2,
        top: 0,
        child: MediaQuery(
          data: MediaQueryData(size: Size(width, width * 3), devicePixelRatio: pixelRatio),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Theme(
              data: ThemeData.dark(useMaterial3: true),
              child: Material(
                type: MaterialType.transparency,
                child: RepaintBoundary(
                  key: boundaryKey,
                  child: SizedBox(width: width, child: card),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    overlayState.insert(entry);

    // ننتظر اكتمال دورتَي رسم كاملتين لضمان انتهاء التخطيط قبل الالتقاط
    await WidgetsBinding.instance.endOfFrame;
    await WidgetsBinding.instance.endOfFrame;
    await Future<void>.delayed(const Duration(milliseconds: 60));
    completer.complete();
    await completer.future;

    try {
      final renderObject = boundaryKey.currentContext?.findRenderObject();
      if (renderObject is! RenderRepaintBoundary) {
        throw StateError('تعذّر تجهيز عنصر الالتقاط.');
      }
      final image = await renderObject.toImage(pixelRatio: pixelRatio);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) throw StateError('تعذّر توليد بيانات الصورة.');
      return byteData.buffer.asUint8List();
    } finally {
      entry.remove();
    }
  }

  static Future<File> _writeTempFile(Uint8List bytes, String fileName) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$fileName.png');
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  /// يحفظ الصورة في معرض صور الجهاز
  static Future<void> saveToGallery(Uint8List bytes, String fileName) async {
    await Gal.putImageBytes(bytes, name: fileName, album: 'eGaming');
  }

  /// يفتح نافذة مشاركة النظام (واتساب، تيليغرام، إنستغرام...)
  static Future<void> share(Uint8List bytes, String fileName, {String? text}) async {
    final file = await _writeTempFile(bytes, fileName);
    await SharePlus.instance.share(
      ShareParams(files: [XFile(file.path)], text: text ?? 'من تطبيق eGaming 🏆'),
    );
  }
}
