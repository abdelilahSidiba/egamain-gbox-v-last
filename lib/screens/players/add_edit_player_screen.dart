import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../data/player_provider.dart';
import '../../l10n/app_strings.dart';
import '../../models/player.dart';
import '../../theme/app_theme.dart';
import '../../widgets/design_system.dart';
import '../../widgets/team_badge.dart';
import 'logo_picker_screen.dart';

/// شاشة إضافة لاعب جديد، أو تعديل لاعب موجود إن مُرِّر [existingPlayer]
/// (الفصل 2.3 / 2.7)
class AddEditPlayerScreen extends StatefulWidget {
  final Player? existingPlayer;
  const AddEditPlayerScreen({super.key, this.existingPlayer});

  @override
  State<AddEditPlayerScreen> createState() => _AddEditPlayerScreenState();
}

class _AddEditPlayerScreenState extends State<AddEditPlayerScreen> {
  late final TextEditingController _nameController;
  String? _photoPath;
  String? _logoAssetPath;
  String? _colorHex;
  String? _displayLogoName; // اسم الفريق المختار (لعرضه في الشعار المولّد)
  bool _isSaving = false;

  bool get _isEditing => widget.existingPlayer != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existingPlayer?.name ?? '');
    _photoPath = widget.existingPlayer?.photoPath;
    _logoAssetPath = widget.existingPlayer?.logoAssetPath;
    _colorHex = widget.existingPlayer?.colorHex;
    _displayLogoName = widget.existingPlayer?.name;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (image != null) {
      setState(() {
        _photoPath = image.path;
        _logoAssetPath = null; // الصورة الشخصية تُغني عن شعار المكتبة
      });
    }
  }

  Future<void> _pickLogo() async {
    final result = await Navigator.of(context).push<SelectedLogo>(
      MaterialPageRoute(builder: (_) => const LogoPickerScreen()),
    );
    if (result != null) {
      setState(() {
        _colorHex = result.colorHex;
        _displayLogoName = result.name;
        _photoPath = null; // شعار المكتبة يُغني عن الصورة الشخصية
      });
    }
  }

  Future<void> _save({bool confirmDuplicate = false}) async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      _showSnack(context.tr('player_name_required'));
      return;
    }

    setState(() => _isSaving = true);
    final provider = context.read<PlayerProvider>();

    if (_isEditing) {
      final updated = widget.existingPlayer!.copyWith(
        name: name,
        photoPath: _photoPath,
        logoAssetPath: _logoAssetPath,
        colorHex: _colorHex,
      );
      await provider.updatePlayer(updated);
      setState(() => _isSaving = false);
      if (mounted) Navigator.of(context).pop();
      return;
    }

    final result = await provider.addPlayer(
      name: name,
      photoPath: _photoPath,
      logoAssetPath: _logoAssetPath,
      colorHex: _colorHex,
      confirmDuplicateName: confirmDuplicate,
    );

    setState(() => _isSaving = false);

    if (result.isSuccess) {
      if (mounted) Navigator.of(context).pop();
    } else if (result.isDuplicateWarning) {
      _showDuplicateNameDialog(name);
    } else {
      _showSnack(result.errorMessage ?? context.tr('player_unexpected_error'));
    }
  }

  void _showDuplicateNameDialog(String name) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.tr('player_duplicate_title')),
        content: Text(context.trp('player_duplicate_message', [name])),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(context.tr('action_cancel')),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop();
              _save(confirmDuplicate: true);
            },
            child: Text(context.tr('player_duplicate_confirm')),
          ),
        ],
      ),
    );
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? context.tr('player_edit_title') : context.tr('player_add_title'))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Stack(
              children: [
                GlowAvatarPlaceholder(
                  size: 108,
                  color: AppTheme.accentBlue,
                  child: TeamBadge(
                    name: _displayLogoName ?? (_nameController.text.isEmpty ? '?' : _nameController.text),
                    colorHex: _colorHex,
                    photoPath: _photoPath,
                    assetPath: _logoAssetPath,
                    size: 96,
                  ),
                ),
                Positioned(
                  bottom: 2,
                  left: 2,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.accentGold,
                    ),
                    child: const Icon(Icons.add, size: 16, color: Color(0xFF16130A)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _nameController,
            decoration: InputDecoration(
              labelText: context.tr('player_name_label'),
              prefixIcon: const Icon(Icons.person_outline),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinePillButton(
                  label: context.tr('player_choose_logo'),
                  icon: Icons.shield_outlined,
                  onPressed: _pickLogo,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinePillButton(
                  label: context.tr('player_photo_from_phone'),
                  icon: Icons.photo_camera_outlined,
                  onPressed: _pickPhoto,
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          _isSaving
              ? const Center(child: CircularProgressIndicator())
              : GradientActionButton(
                  label: _isEditing ? context.tr('player_save_changes') : context.tr('player_add_button'),
                  icon: Icons.person_add_alt_1,
                  onPressed: () => _save(),
                ),
        ],
      ),
    );
  }
}
