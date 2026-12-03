import 'package:material_ui/material_ui.dart';
import 'package:print_money/core/l10n/app_localizations.dart';
import 'package:print_money/data/models/user_profile.dart';
import 'package:print_money/features/profile/controllers/profile_controller.dart';
import 'package:print_money/features/profile/screens/faq_screen.dart';
import 'package:print_money/features/profile/screens/options_screen.dart';
import 'package:print_money/features/profile/screens/privacy_data_screen.dart';
import 'package:print_money/features/profile/widgets/edit_profile_sheet.dart';
import 'package:print_money/features/profile/widgets/household_card.dart';
import 'package:print_money/features/profile/widgets/profile_header_card.dart';
import 'package:print_money/shared/themes/app_theme.dart';
import 'package:print_money/shared/widgets/app_card.dart';
import 'package:print_money/shared/widgets/section_header.dart';

/// Main Profile screen with profile card, household management,
/// and navigation to Options, Privacy & Data, and FAQ.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.controller,
    this.onDataDeleted,
    this.overviewTutorialKey,
    this.onReplayTutorial,
  });

  final ProfileController controller;
  final Future<void> Function()? onDataDeleted;
  final Key? overviewTutorialKey;
  final VoidCallback? onReplayTutorial;

  void _showFeedback(BuildContext context, bool success, String successMsg) {
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? successMsg
              : (controller.errorMessage ?? l10n.backendOfflineBanner),
        ),
      ),
    );
  }

  void _openEditProfileSheet(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => EditProfileSheet(
        profile: controller.profile,
        onSave: ({
          required name,
          required subtitle,
          required monthlyReferenceDay,
          monthlyIncome,
        }) async {
          final ok = await controller.updateProfileInfo(
            name: name,
            subtitle: subtitle,
            monthlyReferenceDay: monthlyReferenceDay,
            monthlyIncome: monthlyIncome,
          );
          if (context.mounted) {
            _showFeedback(context, ok, l10n.savedSuccessfully);
          }
        },
      ),
    );
  }

  Future<void> _openPersonDialog(
    BuildContext context, {
    HouseholdMember? existing,
  }) async {
    final l10n = AppLocalizations.of(context);
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: existing?.name ?? '');
    final roleController = TextEditingController(
      text: existing?.role ?? (l10n.isPortuguese ? 'Familiar' : 'Family'),
    );

    final submitted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(existing == null ? l10n.addPerson : l10n.editPerson),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  autofocus: true,
                  decoration: InputDecoration(labelText: l10n.nameLabel),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? l10n.requiredField
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: roleController,
                  decoration: InputDecoration(labelText: l10n.roleLabel),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState?.validate() ?? false) {
                  Navigator.of(dialogContext).pop(true);
                }
              },
              child: Text(existing == null ? l10n.add : l10n.save),
            ),
          ],
        );
      },
    );

    if (submitted == true && context.mounted) {
      final ok = existing == null
          ? await controller.addHouseholdMember(
              name: nameController.text,
              role: roleController.text,
            )
          : await controller.updateHouseholdMember(
              id: existing.id,
              name: nameController.text,
              role: roleController.text,
            );
      if (context.mounted) {
        _showFeedback(
          context,
          ok,
          existing == null ? l10n.addedSuccessfully : l10n.savedSuccessfully,
        );
      }
    }

    nameController.dispose();
    roleController.dispose();
  }

  Future<void> _confirmRemovePerson(
    BuildContext context,
    HouseholdMember member,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.confirmDeletePersonTitle),
        content: Text(l10n.confirmDeletePersonBody(member.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      final ok = await controller.removeHouseholdMember(member.id);
      if (context.mounted) {
        _showFeedback(context, ok, l10n.deletedSuccessfully);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final l10n = AppLocalizations.of(context);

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
                SectionHeader(
                  title: l10n.profileTitle,
                  subtitle: l10n.profileSubtitle,
                  trailing: IconButton(
                    tooltip: l10n.refresh,
                    onPressed: controller.isLoading
                        ? null
                        : controller.refreshFromBackend,
                    icon: Icon(Icons.refresh, color: tokens.textSecondary),
                  ),
                ),
                if (controller.isLoading) ...[
                  const SizedBox(height: 12),
                  const LinearProgressIndicator(),
                ],
                if (controller.errorMessage != null) ...[
                  const SizedBox(height: 12),
                  AppCard(
                    padding: const EdgeInsets.all(12),
                    backgroundColor: AppColors.warning.withValues(alpha: 0.12),
                    borderColor: AppColors.warning.withValues(alpha: 0.4),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.cloud_off_outlined,
                          color: AppColors.warning,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            l10n.backendOfflineBanner,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                        TextButton(
                          onPressed: controller.refreshFromBackend,
                          child: Text(l10n.retry),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                ProfileHeaderCard(
                  key: overviewTutorialKey,
                  profile: profile,
                  onEditPressed: () => _openEditProfileSheet(context),
                ),
                const SizedBox(height: 14),
                HouseholdCard(
                  members: profile.members,
                  onAddMember: () => _openPersonDialog(context),
                  onEditMember: (member) =>
                      _openPersonDialog(context, existing: member),
                  onRemoveMember: (member) =>
                      _confirmRemovePerson(context, member),
                ),
                const SizedBox(height: 18),
                _ProfileMenuTile(
                  icon: Icons.tune_outlined,
                  iconColor: tokens.accent,
                  title: l10n.optionsTitle,
                  subtitle: l10n.optionsSubtitle,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => OptionsScreen(controller: controller),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
                _ProfileMenuTile(
                  icon: Icons.shield_outlined,
                  iconColor: AppColors.positive,
                  title: l10n.privacyTitle,
                  subtitle: l10n.privacySubtitle,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => PrivacyDataScreen(
                          onDeleteAllData: () async {
                            final ok = await controller.deleteAllUserData();
                            if (ok && onDataDeleted != null) {
                              await onDataDeleted!();
                            }
                            return ok;
                          },
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
                _ProfileMenuTile(
                  icon: Icons.help_outline,
                  iconColor: AppColors.statisticsAccent,
                  title: l10n.faqTitle,
                  subtitle: l10n.faqSubtitle,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const FaqScreen(),
                      ),
                    );
                  },
                ),
                if (onReplayTutorial != null) ...[
                  const SizedBox(height: 10),
                  _ProfileMenuTile(
                    key: const ValueKey<String>('replay_tutorial_tile'),
                    icon: Icons.cloud_outlined,
                    iconColor: AppColors.info,
                    title: l10n.tutorialMenuTitle,
                    subtitle: l10n.tutorialMenuSubtitle,
                    onTap: onReplayTutorial!,
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ProfileMenuTile extends StatelessWidget {
  const _ProfileMenuTile({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: tokens.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: tokens.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: tokens.textMuted),
        ],
      ),
    );
  }
}
