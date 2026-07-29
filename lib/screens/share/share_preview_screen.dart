import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../l10n/app_strings.dart';
import '../../services/share_card_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/design_system.dart';
import '../../widgets/motion.dart';

/// شاشة معاينة "صورة المشاركة" بعد توليدها — تعرض الصورة النهائية وتتيح:
/// حفظ في الهاتف / مشاركة مباشرة / إعادة الإنشاء (الفصل 11: سابعًا)
class SharePreviewScreen extends StatefulWidget {
  final String fileName;
  final Widget Function() cardBuilder;

  const SharePreviewScreen({super.key, required this.fileName, required this.cardBuilder});

  @override
  State<SharePreviewScreen> createState() => _SharePreviewScreenState();
}

class _SharePreviewScreenState extends State<SharePreviewScreen> {
  Uint8List? _bytes;
  bool _generating = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _generate());
  }

  Future<void> _generate() async {
    setState(() {
      _generating = true;
      _error = null;
    });
    try {
      final bytes = await ShareCardService.captureWidget(context, card: widget.cardBuilder());
      if (!mounted) return;
      setState(() {
        _bytes = bytes;
        _generating = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = context.tr('share_gen_failed');
        _generating = false;
      });
    }
  }

  Future<void> _save() async {
    if (_bytes == null) return;
    try {
      await ShareCardService.saveToGallery(_bytes!, widget.fileName);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.tr('share_saved'))));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.tr('share_save_failed'))));
    }
  }

  Future<void> _share() async {
    if (_bytes == null) return;
    await ShareCardService.share(_bytes!, widget.fileName);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('share_preview_title'))),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: _generating
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: 16),
                        Text(context.tr('share_generating')),
                      ],
                    )
                  : _error != null
                      ? Text(_error!, style: const TextStyle(color: AppTheme.accentRed))
                      : InteractiveViewer(
                          maxScale: 4,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Image.memory(_bytes!, fit: BoxFit.contain),
                            ),
                          ),
                        ),
            ),
          ),
          if (!_generating && _bytes != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: OutlinePillButton(label: context.tr('share_regenerate'), icon: Icons.refresh, onPressed: _generate),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinePillButton(label: context.tr('share_save_to_phone'), icon: Icons.download_outlined, onPressed: _save),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  GradientActionButton(label: context.tr('share_now'), icon: Icons.share_outlined, onPressed: _share),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
