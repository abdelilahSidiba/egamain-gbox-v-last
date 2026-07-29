import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../l10n/app_strings.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/design_system.dart';
import '../../../widgets/motion.dart';
import '../../../widgets/team_badge.dart';
import '../../players/logo_picker_screen.dart';
import '../wizard_state.dart';

class Step2Info extends StatefulWidget {
  const Step2Info({super.key});

  @override
  State<Step2Info> createState() => _Step2InfoState();
}

class _Step2InfoState extends State<Step2Info> {
  late final TextEditingController _nameController;
  late final TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    final state = context.read<WizardState>();
    _nameController = TextEditingController(text: state.name);
    _notesController = TextEditingController(text: state.notes ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final state = context.read<WizardState>();
    final picked = await showDatePicker(
      context: context,
      initialDate: state.tournamentDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) state.updateInfo(date: picked);
  }

  /// الشعار: من مكتبة الأندية/المنتخبات داخل التطبيق، أو صورة من الهاتف
  /// (الكاميرا أو المعرض)، أو إزالة الصورة والرجوع للشعار الافتراضي (الفصل 3.6)
  Future<void> _showLogoOptions() async {
    final state = context.read<WizardState>();
    final choice = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppTheme.isDark(context) ? AppTheme.surfaceDark : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        side: BorderSide(color: AppTheme.accentBlue, width: 1),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.textMutedOnBg(context).withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.shield_outlined, color: AppTheme.accentBlue),
              title: Text(context.tr('step2_logo_library')),
              onTap: () => Navigator.of(context).pop('library'),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined, color: AppTheme.accentBlue),
              title: Text(context.tr('step2_logo_gallery')),
              onTap: () => Navigator.of(context).pop('gallery'),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined, color: AppTheme.accentBlue),
              title: Text(context.tr('step2_logo_camera')),
              onTap: () => Navigator.of(context).pop('camera'),
            ),
            if (state.logoImagePath != null)
              ListTile(
                leading: const Icon(Icons.restart_alt, color: AppTheme.accentRed),
                title: Text(context.tr('step2_logo_reset'), style: const TextStyle(color: AppTheme.accentRed)),
                onTap: () => Navigator.of(context).pop('reset'),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );

    if (!mounted || choice == null) return;

    switch (choice) {
      case 'library':
        final result = await Navigator.of(context).push<SelectedLogo>(
          MaterialPageRoute(builder: (_) => const LogoPickerScreen()),
        );
        if (result != null) {
          state.setLogoImage(null);
          state.primaryColorHex = result.colorHex;
          state.updateInfo(); // لإشعار المستمعين بتحديث اللون
        }
        break;
      case 'gallery':
      case 'camera':
        final picker = ImagePicker();
        final image = await picker.pickImage(
          source: choice == 'gallery' ? ImageSource.gallery : ImageSource.camera,
          imageQuality: 85,
        );
        if (image != null) state.setLogoImage(image.path);
        break;
      case 'reset':
        state.setLogoImage(null);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WizardState>();
    final color = AppTheme.colorFromHex(state.primaryColorHex);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        EntranceFade(
          child: Center(
            child: PressableScale(
              onTap: _showLogoOptions,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  GlowAvatarPlaceholder(
                    size: 108,
                    color: color,
                    child: state.logoImagePath != null
                        ? ClipOval(
                            child: Image.file(
                              File(state.logoImagePath!),
                              width: 90,
                              height: 90,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => _defaultLogoIcon(color),
                            ),
                          )
                        : (state.name.trim().isEmpty
                            ? _defaultLogoIcon(color)
                            : TeamBadge(name: state.name, colorHex: state.primaryColorHex, size: 90)),
                  ),
                  Positioned(
                    bottom: -2,
                    left: -2,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.accentGold,
                        border: Border.all(color: AppTheme.bg(context), width: 2),
                      ),
                      child: const Icon(Icons.camera_alt, size: 15, color: Colors.black),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: Text(context.tr('step2_logo_hint'), style: TextStyle(fontSize: 11.5, color: AppTheme.textMutedOnBg(context))),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _nameController,
          decoration: InputDecoration(labelText: context.tr('step2_name_label'), prefixIcon: const Icon(Icons.emoji_events_outlined)),
          onChanged: (v) => context.read<WizardState>().updateInfo(name: v),
        ),
        const SizedBox(height: 16),
        GlowCard(
          padding: EdgeInsets.zero,
          borderColor: AppTheme.accentBlue,
          onTap: _pickDate,
          child: ListTile(
            leading: const Icon(Icons.calendar_today_outlined, color: AppTheme.accentBlue),
            title: Text(
              state.tournamentDate == null
                  ? context.tr('step2_date_label')
                  : DateFormat('yyyy/MM/dd').format(state.tournamentDate!),
              style: TextStyle(color: AppTheme.textOnBg(context)),
            ),
            trailing: Icon(Icons.edit_calendar_outlined, color: AppTheme.textMutedOnBg(context)),
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _notesController,
          maxLines: 3,
          decoration: InputDecoration(
            labelText: context.tr('step2_notes_label'),
            hintText: context.tr('step2_notes_hint'),
            prefixIcon: const Icon(Icons.notes_outlined),
          ),
          onChanged: (v) => context.read<WizardState>().updateInfo(notes: v),
        ),
        if (state.isCustomType) ...[
          const SizedBox(height: 16),
          _CustomTeamCountField(state: state),
        ],
        const SizedBox(height: 20),
        _ColorPicker(state: state),
      ],
    );
  }

  Widget _defaultLogoIcon(Color color) {
    return Icon(Icons.emoji_events, size: 46, color: color);
  }
}

/// اختيار عدد الفرق المشاركة — للبطولات المخصصة فقط (الفصل 3.5)
/// يظهر عدد اللاعبين الذي يجب اختياره لاحقًا بنفس هذا الرقم بالضبط.
class _CustomTeamCountField extends StatelessWidget {
  final WizardState state;
  const _CustomTeamCountField({required this.state});

  @override
  Widget build(BuildContext context) {
    return GlowCard(
      borderColor: AppTheme.accentGold,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(context.tr('step2_team_count_label'), style: TextStyle(fontWeight: FontWeight.w800, color: AppTheme.textOnBg(context))),
              ),
              _StepperButton(
                icon: Icons.remove,
                onPressed: () {
                  final current = state.customTeamCount ?? 4;
                  if (current > 2) state.setCustomTeamCount(current - 1);
                },
              ),
              SizedBox(
                width: 40,
                child: Text(
                  '${state.customTeamCount ?? 4}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.accentGold),
                ),
              ),
              _StepperButton(
                icon: Icons.add,
                onPressed: () {
                  final current = state.customTeamCount ?? 4;
                  state.setCustomTeamCount(current + 1);
                },
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            context.tr('step2_team_count_hint'),
            style: TextStyle(fontSize: 11.5, color: AppTheme.textMutedOnBg(context)),
          ),
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  const _StepperButton({required this.icon, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onPressed,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppTheme.accentBlue.withValues(alpha: 0.6)),
        ),
        child: Icon(icon, size: 18, color: AppTheme.accentBlue),
      ),
    );
  }
}

class _ColorPicker extends StatelessWidget {
  final WizardState state;
  const _ColorPicker({required this.state});

  static const _palette = [
    '#1565C0', '#C8102E', '#0A1F44', '#3D195B',
    '#D4AF37', '#009639', '#8B0000', '#1E90FF',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.tr('step2_color_label'), style: const TextStyle(fontWeight: FontWeight.w800, color: AppTheme.accentGold)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: _palette.map((hex) {
            final color = AppTheme.colorFromHex(hex);
            final isSelected = state.primaryColorHex == hex;
            return PressableScale(
              onTap: () {
                state.primaryColorHex = hex;
                state.updateInfo();
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: isSelected ? 2.5 : 0),
                  boxShadow: isSelected
                      ? [BoxShadow(color: color.withValues(alpha: 0.7), blurRadius: 12, spreadRadius: 1)]
                      : null,
                ),
                alignment: Alignment.center,
                child: isSelected ? const Icon(Icons.check, color: Colors.white, size: 18) : null,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
