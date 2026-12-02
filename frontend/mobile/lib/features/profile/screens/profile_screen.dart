import 'package:material_ui/material_ui.dart';
import 'package:print_money/features/profile/controllers/profile_controller.dart';
import 'package:print_money/features/profile/widgets/edit_profile_sheet.dart';
import 'package:print_money/features/profile/widgets/household_card.dart';
import 'package:print_money/features/profile/widgets/preferences_card.dart';
import 'package:print_money/features/profile/widgets/profile_header_card.dart';
import 'package:print_money/shared/themes/app_theme.dart';
import 'package:print_money/shared/widgets/section_header.dart';

/// Profile and general app preferences screen.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.controller,
  });

  final ProfileController controller;

  void _openEditProfileSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => EditProfileSheet(
        profile: controller.profile,
        onSave: ({
          required name,
          required subtitle,
          required monthlyReferenceDay,
        }) {
          controller.updateProfileInfo(
            name: name,
            subtitle: subtitle,
            monthlyReferenceDay: monthlyReferenceDay,
          );
        },
      ),
    );
  }

  Future<void> _openAddMemberDialog(BuildContext context) async {
    final nameController = TextEditingController();
    final roleController = TextEditingController(text: 'Familiar');

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text(
            'Adicionar pessoa',
            style: TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Nome'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: roleController,
                decoration: const InputDecoration(
                  labelText: 'Relação (ex.: Familiar, Parceiro)',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                controller.addHouseholdMember(
                  name: nameController.text,
                  role: roleController.text,
                );
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Adicionar'),
            ),
          ],
        );
      },
    );

    nameController.dispose();
    roleController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final profile = controller.profile;

        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 920),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
              children: [
                const SectionHeader(
                  title: 'Perfil',
                  subtitle: 'Pessoas e preferências da aplicação',
                ),
                const SizedBox(height: 18),
                ProfileHeaderCard(
                  profile: profile,
                  onEditPressed: () => _openEditProfileSheet(context),
                ),
                const SizedBox(height: 14),
                HouseholdCard(
                  members: profile.members,
                  onAddMember: () => _openAddMemberDialog(context),
                  onRemoveMember: controller.removeHouseholdMember,
                ),
                const SizedBox(height: 14),
                PreferencesCard(
                  preferences: profile.preferences,
                  onCurrencySelected: (code, symbol) =>
                      controller.setCurrency(code: code, symbol: symbol),
                  onToggleGlobalAlerts: controller.toggleGlobalLimitAlerts,
                  onTogglePercentages: controller.toggleShowPercentages,
                  onToggleCompactCards: controller.toggleCompactCategoryCards,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
