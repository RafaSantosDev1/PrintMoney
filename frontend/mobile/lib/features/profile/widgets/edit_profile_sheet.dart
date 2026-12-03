import 'package:material_ui/material_ui.dart';
import 'package:print_money/core/l10n/app_localizations.dart';
import 'package:print_money/data/models/user_profile.dart';
import 'package:print_money/shared/themes/app_theme.dart';

/// Modal bottom sheet with validation to edit profile details.
class EditProfileSheet extends StatefulWidget {
  const EditProfileSheet({
    super.key,
    required this.profile,
    required this.onSave,
  });

  final UserProfile profile;
  final Future<void> Function({
    required String name,
    required String subtitle,
    required int monthlyReferenceDay,
    double? monthlyIncome,
  })
  onSave;

  @override
  State<EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<EditProfileSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _subtitleController;
  late final TextEditingController _incomeController;
  late int _referenceDay;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile.name);
    _subtitleController = TextEditingController(text: widget.profile.subtitle);
    _incomeController = TextEditingController(
      text: widget.profile.monthlyIncome > 0
          ? widget.profile.monthlyIncome.toStringAsFixed(2)
          : '',
    );
    _referenceDay = widget.profile.monthlyReferenceDay;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _subtitleController.dispose();
    _incomeController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final rawIncome = _incomeController.text.trim();
    final parsedIncome = rawIncome.isEmpty
        ? 0.0
        : (double.tryParse(rawIncome.replaceAll(',', '.')) ?? 0.0);
    setState(() => _submitting = true);
    await widget.onSave(
      name: _nameController.text,
      subtitle: _subtitleController.text,
      monthlyReferenceDay: _referenceDay,
      monthlyIncome: parsedIncome,
    );
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final l10n = AppLocalizations.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 24 + bottomInset),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.editProfile,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: tokens.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(labelText: l10n.nameLabel),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? l10n.requiredField
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _subtitleController,
                decoration: InputDecoration(labelText: l10n.descriptionLabel),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _incomeController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText:
                      '${l10n.monthlyIncomeLabel} (${widget.profile.preferences.currencySymbol}) · ${l10n.optional}',
                  hintText: '0.00',
                ),
                validator: (value) {
                  final raw = (value ?? '').trim();
                  if (raw.isEmpty) {
                    return null;
                  }
                  final parsed = double.tryParse(raw.replaceAll(',', '.'));
                  if (parsed == null || parsed < 0) {
                    return l10n.invalidAmount;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Text(
                l10n.monthlyCycleDay(_referenceDay),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: tokens.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Slider(
                value: _referenceDay.toDouble(),
                min: 1,
                max: 28,
                divisions: 27,
                activeColor: tokens.accent,
                label: '$_referenceDay',
                onChanged: (value) {
                  setState(() => _referenceDay = value.round());
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _submitting
                          ? null
                          : () => Navigator.of(context).pop(),
                      child: Text(l10n.cancel),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _submitting ? null : _handleSave,
                      child: Text(l10n.save),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
