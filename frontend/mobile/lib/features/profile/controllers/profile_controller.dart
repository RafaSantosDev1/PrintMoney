import 'package:material_ui/material_ui.dart';
import 'package:print_money/data/models/user_profile.dart';
import 'package:print_money/data/services/demo_profile_service.dart';

/// Manages profile information, household group size/members, and preferences.
class ProfileController extends ChangeNotifier {
  ProfileController({ProfileDataService? dataService})
    : _profile = (dataService ?? const DemoProfileService())
          .loadInitialProfile();

  UserProfile _profile;
  int _memberSequence = 3;

  UserProfile get profile => _profile;

  void updateProfileInfo({
    required String name,
    required String subtitle,
    required int monthlyReferenceDay,
  }) {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      return;
    }

    _profile = _profile.copyWith(
      name: trimmedName,
      subtitle: subtitle.trim().isEmpty
          ? 'Organização pessoal e familiar'
          : subtitle.trim(),
      monthlyReferenceDay: monthlyReferenceDay.clamp(1, 28),
    );
    notifyListeners();
  }

  void addHouseholdMember({required String name, String role = 'Familiar'}) {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      return;
    }

    final updatedMembers = [
      ..._profile.members,
      HouseholdMember(
        id: 'member_${_memberSequence++}',
        name: trimmedName,
        role: role.trim().isEmpty ? 'Familiar' : role.trim(),
      ),
    ];

    _profile = _profile.copyWith(members: updatedMembers);
    notifyListeners();
  }

  void removeHouseholdMember(String memberId) {
    if (_profile.members.length <= 1) {
      return;
    }

    final updatedMembers = _profile.members
        .where((member) => member.id != memberId)
        .toList(growable: false);

    if (updatedMembers.length == _profile.members.length) {
      return;
    }

    _profile = _profile.copyWith(members: updatedMembers);
    notifyListeners();
  }

  void setCurrency({required String code, required String symbol}) {
    _profile = _profile.copyWith(
      preferences: _profile.preferences.copyWith(
        currencyCode: code,
        currencySymbol: symbol,
      ),
    );
    notifyListeners();
  }

  void toggleGlobalLimitAlerts(bool value) {
    _profile = _profile.copyWith(
      preferences: _profile.preferences.copyWith(globalLimitAlerts: value),
    );
    notifyListeners();
  }

  void toggleShowPercentages(bool value) {
    _profile = _profile.copyWith(
      preferences: _profile.preferences.copyWith(showPercentages: value),
    );
    notifyListeners();
  }

  void toggleCompactCategoryCards(bool value) {
    _profile = _profile.copyWith(
      preferences: _profile.preferences.copyWith(compactCategoryCards: value),
    );
    notifyListeners();
  }
}
