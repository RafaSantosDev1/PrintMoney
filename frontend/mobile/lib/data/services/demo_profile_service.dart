import 'package:print_money/data/models/user_profile.dart';

/// Default empty starter profile used before initial backend sync completes.
class DemoProfileService {
  const DemoProfileService();

  UserProfile loadInitialProfile() {
    return const UserProfile(
      name: 'Utilizador',
      subtitle: 'Organização pessoal e familiar',
      monthlyReferenceDay: 1,
      members: [
        HouseholdMember(id: 'member_1', name: 'Titular', role: 'Principal'),
      ],
      preferences: AppPreferences(),
    );
  }
}
