import 'package:material_ui/material_ui.dart';
import 'package:print_money/data/models/user_profile.dart';
import 'package:print_money/shared/themes/app_theme.dart';

/// Modal sheet to edit basic profile details.
class EditProfileSheet extends StatefulWidget {
  const EditProfileSheet({
    super.key,
    required this.profile,
    required this.onSave,
  });

  final UserProfile profile;
  final void Function({
    required String name,
    required String subtitle,
    required int monthlyReferenceDay,
  })
  onSave;

  @override
  State<EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<EditProfileSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _subtitleController;
  late int _referenceDay;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile.name);
    _subtitleController = TextEditingController(text: widget.profile.subtitle);
    _referenceDay = widget.profile.monthlyReferenceDay;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _subtitleController.dispose();
    super.dispose();
  }

  void _handleSave() {
    widget.onSave(
      name: _nameController.text,
      subtitle: _subtitleController.text,
      monthlyReferenceDay: _referenceDay,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 24 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Editar perfil',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Nome'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _subtitleController,
              decoration: const InputDecoration(
                labelText: 'Descrição (ex.: Organização familiar)',
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Dia de início do mês: dia $_referenceDay',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
            Slider(
              value: _referenceDay.toDouble(),
              min: 1,
              max: 28,
              divisions: 27,
              activeColor: AppColors.primary,
              label: 'Dia $_referenceDay',
              onChanged: (value) {
                setState(() => _referenceDay = value.round());
              },
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _handleSave,
                child: const Text('Guardar perfil'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
