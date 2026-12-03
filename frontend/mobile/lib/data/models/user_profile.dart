import 'package:material_ui/material_ui.dart';

/// Represents a person included to contextualize personal or household budgets.
class HouseholdMember {
  const HouseholdMember({
    required this.id,
    required this.name,
    required this.role,
  });

  factory HouseholdMember.fromJson(Map<String, dynamic> json) {
    return HouseholdMember(
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      role: (json['role'] as String?) ?? 'Familiar',
    );
  }

  final String id;
  final String name;
  final String role;
}

/// Notification alert preferences for budget thresholds.
class NotificationPreferences {
  const NotificationPreferences({
    this.enabled = true,
    this.notifyOnApproach = true,
    this.notifyOnReach = true,
    this.notifyOnExceed = true,
    this.defaultWarningThreshold = 80,
  });

  factory NotificationPreferences.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const NotificationPreferences();
    }
    return NotificationPreferences(
      enabled: (json['enabled'] as bool?) ?? true,
      notifyOnApproach: (json['notifyOnApproach'] as bool?) ?? true,
      notifyOnReach: (json['notifyOnReach'] as bool?) ?? true,
      notifyOnExceed: (json['notifyOnExceed'] as bool?) ?? true,
      defaultWarningThreshold:
          (json['defaultWarningThreshold'] as num?)?.round() ?? 80,
    );
  }

  final bool enabled;
  final bool notifyOnApproach;
  final bool notifyOnReach;
  final bool notifyOnExceed;
  final int defaultWarningThreshold;

  NotificationPreferences copyWith({
    bool? enabled,
    bool? notifyOnApproach,
    bool? notifyOnReach,
    bool? notifyOnExceed,
    int? defaultWarningThreshold,
  }) {
    return NotificationPreferences(
      enabled: enabled ?? this.enabled,
      notifyOnApproach: notifyOnApproach ?? this.notifyOnApproach,
      notifyOnReach: notifyOnReach ?? this.notifyOnReach,
      notifyOnExceed: notifyOnExceed ?? this.notifyOnExceed,
      defaultWarningThreshold:
          defaultWarningThreshold ?? this.defaultWarningThreshold,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'enabled': enabled,
      'notifyOnApproach': notifyOnApproach,
      'notifyOnReach': notifyOnReach,
      'notifyOnExceed': notifyOnExceed,
      'defaultWarningThreshold': defaultWarningThreshold,
    };
  }
}

/// General visual, language, theme, and notification preferences.
class AppPreferences {
  const AppPreferences({
    this.languageCode = 'pt',
    this.themeMode = ThemeMode.system,
    this.currencySymbol = '€',
    this.currencyCode = 'EUR',
    this.showPercentages = true,
    this.compactCategoryCards = false,
    this.notifications = const NotificationPreferences(),
  });

  factory AppPreferences.fromJson(Map<String, dynamic> json) {
    return AppPreferences(
      languageCode: (json['language'] as String?) ?? 'pt',
      themeMode: parseThemeMode(json['themeMode'] as String?),
      currencyCode: (json['currencyCode'] as String?) ?? 'EUR',
      currencySymbol: (json['currencySymbol'] as String?) ?? '€',
      showPercentages: (json['showPercentages'] as bool?) ?? true,
      compactCategoryCards: (json['compactCategoryCards'] as bool?) ?? false,
      notifications: NotificationPreferences.fromJson(
        json['notifications'] as Map<String, dynamic>?,
      ),
    );
  }

  final String languageCode;
  final ThemeMode themeMode;
  final String currencySymbol;
  final String currencyCode;
  final bool showPercentages;
  final bool compactCategoryCards;
  final NotificationPreferences notifications;

  bool get globalLimitAlerts => notifications.enabled;

  Locale get locale => Locale(languageCode == 'en' ? 'en' : 'pt');

  String get themeModeKey => switch (themeMode) {
    ThemeMode.light => 'light',
    ThemeMode.dark => 'dark',
    ThemeMode.system => 'system',
  };

  static ThemeMode parseThemeMode(String? value) {
    return switch (value) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  AppPreferences copyWith({
    String? languageCode,
    ThemeMode? themeMode,
    String? currencySymbol,
    String? currencyCode,
    bool? showPercentages,
    bool? compactCategoryCards,
    NotificationPreferences? notifications,
  }) {
    return AppPreferences(
      languageCode: languageCode ?? this.languageCode,
      themeMode: themeMode ?? this.themeMode,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      currencyCode: currencyCode ?? this.currencyCode,
      showPercentages: showPercentages ?? this.showPercentages,
      compactCategoryCards: compactCategoryCards ?? this.compactCategoryCards,
      notifications: notifications ?? this.notifications,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'language': languageCode,
      'themeMode': themeModeKey,
      'currencyCode': currencyCode,
      'currencySymbol': currencySymbol,
      'showPercentages': showPercentages,
      'compactCategoryCards': compactCategoryCards,
      'notifications': notifications.toJson(),
    };
  }
}

/// User profile and household group context model.
class UserProfile {
  const UserProfile({
    required this.name,
    required this.subtitle,
    required this.monthlyReferenceDay,
    this.monthlyIncome = 0,
    required this.members,
    required this.preferences,
  });

  factory UserProfile.fromApi({
    required Map<String, dynamic> profileJson,
    required List<HouseholdMember> members,
    required AppPreferences preferences,
  }) {
    return UserProfile(
      name: (profileJson['name'] as String?) ?? 'Utilizador',
      subtitle:
          (profileJson['subtitle'] as String?) ??
          'Organização pessoal e familiar',
      monthlyReferenceDay:
          (profileJson['monthlyReferenceDay'] as num?)?.round() ?? 1,
      monthlyIncome: (profileJson['monthlyIncome'] as num?)?.toDouble() ?? 0,
      members: members,
      preferences: preferences,
    );
  }

  final String name;
  final String subtitle;
  final int monthlyReferenceDay;
  final double monthlyIncome;
  final List<HouseholdMember> members;
  final AppPreferences preferences;

  int get householdCount => members.length;

  UserProfile copyWith({
    String? name,
    String? subtitle,
    int? monthlyReferenceDay,
    double? monthlyIncome,
    List<HouseholdMember>? members,
    AppPreferences? preferences,
  }) {
    return UserProfile(
      name: name ?? this.name,
      subtitle: subtitle ?? this.subtitle,
      monthlyReferenceDay: monthlyReferenceDay ?? this.monthlyReferenceDay,
      monthlyIncome: monthlyIncome ?? this.monthlyIncome,
      members: members ?? this.members,
      preferences: preferences ?? this.preferences,
    );
  }
}
