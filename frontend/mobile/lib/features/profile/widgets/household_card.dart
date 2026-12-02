import 'package:material_ui/material_ui.dart';
import 'package:print_money/core/l10n/app_localizations.dart';
import 'package:print_money/data/models/user_profile.dart';
import 'package:print_money/shared/themes/app_theme.dart';
import 'package:print_money/shared/widgets/app_card.dart';
import 'package:print_money/shared/widgets/status_badge.dart';

/// Card for adding, editing, and removing people included in budget context.
class HouseholdCard extends StatelessWidget {
  const HouseholdCard({
    super.key,
    required this.members,
    required this.onAddMember,
    required this.onEditMember,
    required this.onRemoveMember,
  });

  final List<HouseholdMember> members;
  final VoidCallback onAddMember;
  final ValueChanged<HouseholdMember> onEditMember;
  final ValueChanged<HouseholdMember> onRemoveMember;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final l10n = AppLocalizations.of(context);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: tokens.accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.groups_outlined,
                  color: tokens.accent,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.householdTitle,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: tokens.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      l10n.householdSubtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: tokens.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              StatusBadge(
                label: l10n.peopleCount(members.length),
                foregroundColor: tokens.textPrimary,
                backgroundColor: tokens.surfaceAlt,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            l10n.householdInfoNote,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: tokens.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          for (var i = 0; i < members.length; i++) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: tokens.surfaceAlt,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.person_outline,
                    size: 18,
                    color: tokens.accent,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          members[i].name,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: tokens.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        Text(
                          members[i].role,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: tokens.textSecondary,
                                fontSize: 12,
                              ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.editPerson,
                    onPressed: () => onEditMember(members[i]),
                    icon: Icon(
                      Icons.edit_outlined,
                      size: 18,
                      color: tokens.textSecondary,
                    ),
                  ),
                  if (members.length > 1)
                    IconButton(
                      tooltip: l10n.delete,
                      onPressed: () => onRemoveMember(members[i]),
                      icon: const Icon(
                        Icons.delete_outline,
                        size: 18,
                        color: AppColors.danger,
                      ),
                    ),
                ],
              ),
            ),
            if (i < members.length - 1) const SizedBox(height: 8),
          ],
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onAddMember,
              icon: const Icon(Icons.person_add_alt_1_outlined, size: 18),
              label: Text(l10n.addPerson),
            ),
          ),
        ],
      ),
    );
  }
}
