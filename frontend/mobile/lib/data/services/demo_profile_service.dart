import 'package:print_money/data/models/user_profile.dart';

/// Contract prepared for future REST API or local persistence integration.
abstract interface class ProfileDataService {
  UserProfile loadInitialProfile();
}

/// Provides demonstration profile and household group configuration.
class DemoProfileService implements ProfileDataService {
  const DemoProfileService();

  @override
  UserProfile loadInitialProfile() {
    return const UserProfile(
      name: 'Rafael Silva',
      subtitle: 'Organização pessoal e familiar',
      monthlyReferenceDay: 1,
      members: [
        HouseholdMember(id: 'member_1', name: 'Rafael', role: 'Titular'),
        HouseholdMember(id: 'member_2', name: 'Ana', role: 'Familiar'),
      ],
      preferences: AppPreferences(
        currencySymbol: '€',
        currencyCode: 'EUR',
        globalLimitAlerts: true,
        showPercentages: true,
        compactCategoryCards: false,
      ),
    );
  }
}
