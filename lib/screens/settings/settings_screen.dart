import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../data/settings_provider.dart';
import '../../l10n/app_strings.dart';
import '../../services/backup_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/backgrounds.dart';
import '../../widgets/design_system.dart';
import '../../widgets/motion.dart';

/// صفحة "الإعدادات" — إدارة المظهر، الأصوات، النسخ الاحتياطي، وإعادة الضبط
/// (الفصل 10 بالكامل). كل التغييرات تُحفظ مباشرة دون زر "حفظ".
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _backupService = BackupService();
  Map<String, int> _counts = {'players': 0, 'tournaments': 0};
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _loadCounts();
  }

  Future<void> _loadCounts() async {
    final counts = await _backupService.getAppInfoCounts();
    if (mounted) setState(() => _counts = counts);
  }

  Future<void> _createBackup() async {
    setState(() => _busy = true);
    try {
      final file = await _backupService.createBackup();
      if (!mounted) return;
      await SharePlus.instance.share(
        ShareParams(files: [XFile(file.path)], text: 'نسخة احتياطية من eGaming'),
      );
      _showSnack('تم إنشاء النسخة الاحتياطية بنجاح.');
    } catch (e) {
      _showSnack('حدث خطأ أثناء إنشاء النسخة الاحتياطية: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restoreBackup() async {
    final confirmed = await _confirmDialog(
      title: 'استعادة نسخة احتياطية',
      message: 'سيتم استبدال جميع البيانات الحالية. هل تريد المتابعة؟',
    );
    if (confirmed != true) return;

    final result = await FilePicker.platform.pickFiles();
    if (result == null || result.files.single.path == null) return;

    setState(() => _busy = true);
    try {
      await _backupService.restoreBackup(File(result.files.single.path!));
      await _loadCounts();
      _showSnack('تمت استعادة النسخة الاحتياطية بنجاح.');
    } catch (e) {
      _showSnack('تعذّرت استعادة الملف: تأكد أنه نسخة احتياطية صحيحة من eGaming.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resetApp() async {
    final confirmed = await _confirmDialog(
      title: '🗑 إعادة ضبط التطبيق',
      message: 'سيتم حذف جميع البطولات واللاعبين والإحصائيات نهائيًا. '
          'لا يمكن التراجع عن هذا الإجراء. هل أنت متأكد؟',
      isDestructive: true,
    );
    if (confirmed != true) return;

    setState(() => _busy = true);
    await _backupService.resetApp();
    await _loadCounts();
    if (mounted) setState(() => _busy = false);
    _showSnack('تم إعادة ضبط التطبيق بالكامل.');
  }

  Future<bool?> _confirmDialog({
    required String title,
    required String message,
    bool isDestructive = false,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('إلغاء')),
          FilledButton.tonal(
            onPressed: () => Navigator.of(context).pop(true),
            style: isDestructive
                ? FilledButton.styleFrom(foregroundColor: AppTheme.accentRed)
                : null,
            child: const Text('تأكيد'),
          ),
        ],
      ),
    );
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();

    return GameScaffold(
      appBar: AppBar(title: Text(context.tr('settings_title'))),
      body: AbsorbPointer(
        absorbing: _busy,
        child: Opacity(
          opacity: _busy ? 0.5 : 1,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              EntranceFade(child: _AppInfoCard(counts: _counts)),
              const SizedBox(height: 20),

              _SectionTitle(context.tr('settings_appearance')),
              EntranceFade(delay: const Duration(milliseconds: 40), child: _buildThemeSelector(context, settings)),

              const SizedBox(height: 20),
              _SectionTitle(context.tr('settings_language')),
              EntranceFade(delay: const Duration(milliseconds: 60), child: const _LanguageSelector()),

              const SizedBox(height: 20),
              _SectionTitle(context.tr('settings_sound_section')),
              EntranceFade(
                delay: const Duration(milliseconds: 80),
                child: GlowCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: Text(context.tr('settings_sound')),
                        value: settings.soundEnabled,
                        onChanged: settings.setSoundEnabled,
                      ),
                      SwitchListTile(
                        title: Text(context.tr('settings_vibration')),
                        value: settings.vibrationEnabled,
                        onChanged: settings.setVibrationEnabled,
                      ),
                      SwitchListTile(
                        title: Text(context.tr('settings_intro_screen')),
                        subtitle: const Text('شاشة احتفالية قصيرة عند بدء بطولة جديدة'),
                        value: settings.introScreenEnabled,
                        onChanged: settings.setIntroScreenEnabled,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),
              _SectionTitle(context.tr('settings_backup_section')),
              EntranceFade(
                delay: const Duration(milliseconds: 120),
                child: GlowCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.backup_outlined, color: AppTheme.accentBlue),
                        title: Text(context.tr('settings_backup_create')),
                        onTap: _createBackup,
                      ),
                      Divider(height: 1, color: AppTheme.accentBlue.withValues(alpha: 0.15)),
                      ListTile(
                        leading: const Icon(Icons.restore_outlined, color: AppTheme.accentBlue),
                        title: Text(context.tr('settings_backup_restore')),
                        onTap: _restoreBackup,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),
              _SectionTitle(context.tr('settings_danger_zone')),
              EntranceFade(
                delay: const Duration(milliseconds: 160),
                child: GlowCard(
                  borderColor: AppTheme.accentRed,
                  padding: EdgeInsets.zero,
                  child: ListTile(
                    leading: const Icon(Icons.delete_forever_outlined, color: AppTheme.accentRed),
                    title: Text(context.tr('settings_reset_app'), style: const TextStyle(color: AppTheme.accentRed)),
                    subtitle: const Text('حذف كل البيانات نهائيًا'),
                    onTap: _resetApp,
                  ),
                ),
              ),

              const SizedBox(height: 20),
              _SectionTitle(context.tr('settings_about')),
              EntranceFade(
                delay: const Duration(milliseconds: 200),
                child: GlowCard(
                  borderColor: AppTheme.accentGold,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('eGaming', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppTheme.textOnBg(context))),
                      const SizedBox(height: 4),
                      Text('تطبيق إدارة بطولات eFootball بين الأصدقاء', style: TextStyle(color: AppTheme.textMutedOnBg(context))),
                      const SizedBox(height: 4),
                      Text('يعمل بالكامل بدون اتصال بالإنترنت', style: TextStyle(color: AppTheme.textMutedOnBg(context))),
                      const SizedBox(height: 14),
                      Divider(color: AppTheme.accentGold.withValues(alpha: 0.2)),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(Icons.code_rounded, size: 16, color: AppTheme.accentGold),
                          const SizedBox(width: 6),
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                style: TextStyle(fontSize: 12.5, color: AppTheme.textMutedOnBg(context), height: 1.4),
                                children: [
                                  TextSpan(text: 'تم تطوير التطبيق بواسطة '),
                                  TextSpan(
                                    text: 'عبد الإله سيديبا',
                                    style: TextStyle(fontWeight: FontWeight.w800, color: AppTheme.accentGold),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildThemeSelector(BuildContext context, SettingsProvider settings) {
    return GlowCard(
      padding: EdgeInsets.zero,
      child: RadioGroup<ThemeMode>(
        groupValue: settings.themeMode,
        onChanged: (v) {
          if (v != null) settings.setThemeMode(v);
        },
        child: Column(
          children: [
            RadioListTile<ThemeMode>(title: Text(context.tr('settings_theme_light')), value: ThemeMode.light),
            RadioListTile<ThemeMode>(title: Text(context.tr('settings_theme_dark')), value: ThemeMode.dark),
            RadioListTile<ThemeMode>(title: Text(context.tr('settings_theme_system')), value: ThemeMode.system),
          ],
        ),
      ),
    );
  }
}

class _AppInfoCard extends StatelessWidget {
  final Map<String, int> counts;
  const _AppInfoCard({required this.counts});

  @override
  Widget build(BuildContext context) {
    return GlowCard(
      borderColor: AppTheme.accentGold,
      child: Row(
        children: [
          const GlowAvatarPlaceholder(
            size: 56,
            color: AppTheme.accentGold,
            child: Icon(Icons.sports_soccer, color: AppTheme.accentGold, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('eGaming', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.textOnBg(context))),
                Text('الإصدار 1.0.0', style: TextStyle(color: AppTheme.textMutedOnBg(context), fontSize: 12)),
                const SizedBox(height: 6),
                Text('👥 ${counts['players']} لاعب  •  🏆 ${counts['tournaments']} بطولة',
                    style: TextStyle(fontSize: 12, color: AppTheme.textOnBg(context))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguageSelector extends StatelessWidget {
  const _LanguageSelector();

  static const _languages = [
    (code: 'ar', label: 'العربية', flag: '🇸🇦'),
    (code: 'en', label: 'English', flag: '🇬🇧'),
    (code: 'fr', label: 'Français', flag: '🇫🇷'),
  ];

  @override
  Widget build(BuildContext context) {
    final localeProvider = context.watch<LocaleProvider>();
    return GlowCard(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
      child: Row(
        children: _languages.map((lang) {
          final selected = localeProvider.locale.languageCode == lang.code;
          return Expanded(
            child: PressableScale(
              onTap: () => context.read<LocaleProvider>().setLocale(Locale(lang.code)),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: selected ? AppTheme.accentGold.withValues(alpha: 0.15) : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  border: Border.all(
                    color: selected ? AppTheme.accentGold : AppTheme.textMutedOnBg(context).withValues(alpha: 0.3),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(lang.flag, style: const TextStyle(fontSize: 18)),
                    const SizedBox(height: 4),
                    Text(
                      lang.label,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                        color: selected ? AppTheme.accentGold : AppTheme.textOnBg(context),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppTheme.accentGold)),
    );
  }
}
