/// Represents a person included to contextualize personal or household stats.
class HouseholdMember {
  const HouseholdMember({
    required this.id,
    required this.name,
    required this.role,
  });

  final String id;
  final String name;
  final String role;
}

/// General visual and notification preferences for the app.
class AppPreferences {
  const AppPreferences({
    this.currencySymbol = '€',
    this.currencyCode = 'EUR',
    this.globalLimitAlerts = true,
    this.showPercentages = true,
    this.compactCategoryCards = false,
  });

  final String currencySymbol;
  final String currencyCode;
  final bool globalLimitAlerts;
  final bool showPercentages;
  final bool compactCategoryCards;

  AppPreferences copyWith({
    String? currencySymbol,
    String? currencyCode,
    bool? globalLimitAlerts,
    bool? showPercentages,
    bool? compactCategoryCards,
  }) {
    return AppPreferences(
      currencySymbol: currencySymbol ?? this.currencySymbol,
      currencyCode: currencyCode ?? this.currencyCode,
      globalLimitAlerts: globalLimitAlerts ?? this.globalLimitAlerts,
      showPercentages: showPercentages ?? this.showPercentages,
      compactCategoryCards: compactCategoryCards ?? this.compactCategoryCards,
    );
  }
}

/// User profile and household context model.
class UserProfile {
  const UserProfile({
    required this.name,
    required this.subtitle,
    required this.monthlyReferenceDay,
    required this.members,
    required this.preferences,
  });

  final String name;
  final String subtitle;
  final int monthlyReferenceDay;
  final List<HouseholdMember> members;
  final AppPreferences preferences;

  int get householdCount => members.length;

  UserProfile copyWith({
    String? name,
    String? subtitle,
    int? monthlyReferenceDay,
    List<HouseholdMember>? members,
    AppPreferences? preferences,
  }) {
    return UserProfile(
      name: name ?? this.name,
      subtitle: subtitle ?? this.subtitle,
      monthlyReferenceDay: monthlyReferenceDay ?? this.monthlyReferenceDay,
      members: members ?? this.members,
      preferences: preferences ?? this.preferences,
    );
  }
}
