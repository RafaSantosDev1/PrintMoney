import 'package:material_ui/material_ui.dart';
import 'package:print_money/core/errors/api_exception.dart';
import 'package:print_money/core/storage/local_preferences_storage.dart';
import 'package:print_money/data/models/user_profile.dart';
import 'package:print_money/data/repositories/finance_repository.dart';
import 'package:print_money/data/services/demo_profile_service.dart';

/// Manages profile info, household members, theme/language persistence,
/// notification preferences, and synchronization with the REST backend.
class ProfileController extends ChangeNotifier {
  ProfileController({
    this._repository,
    LocalPreferencesStorage? localStorage,
    UserProfile? initialProfile,
  }) : _localStorage = localStorage ?? const SharedPreferencesStorage(),
       _profile = initialProfile ?? const DemoProfileService().loadInitialProfile();

  static const String _languageStorageKey = 'print_money_language';
  static const String _themeModeStorageKey = 'print_money_theme_mode';

  final FinanceRepository? _repository;
  final LocalPreferencesStorage _localStorage;

  UserProfile _profile;
  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;
  int _localMemberSeq = 100;

  UserProfile get profile => _profile;
  AppPreferences get preferences => _profile.preferences;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;

  Future<void> initialize() async {
    await _loadLocalPreferences();
    if (_repository != null) {
      await refreshFromBackend();
    }
  }

  Future<void> _loadLocalPreferences() async {
    try {
      final savedLang = await _localStorage.readString(_languageStorageKey);
      final savedTheme = await _localStorage.readString(_themeModeStorageKey);

      if (savedLang != null || savedTheme != null) {
        _profile = _profile.copyWith(
          preferences: _profile.preferences.copyWith(
            languageCode: savedLang ?? _profile.preferences.languageCode,
            themeMode: savedTheme != null
                ? AppPreferences.parseThemeMode(savedTheme)
                : _profile.preferences.themeMode,
          ),
        );
        notifyListeners();
      }
    } catch (_) {
      // Ignore storage read errors in restricted test environments.
    }
  }

  Future<void> _saveLocalPreferences(AppPreferences prefs) async {
    try {
      await _localStorage.writeString(_languageStorageKey, prefs.languageCode);
      await _localStorage.writeString(_themeModeStorageKey, prefs.themeModeKey);
    } catch (_) {
      // Ignore storage write errors in restricted test environments.
    }
  }

  Future<void> refreshFromBackend() async {
    final repo = _repository;
    if (repo == null) {
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final loaded = await repo.loadProfileBundle();
      _profile = loaded;
      await _saveLocalPreferences(loaded.preferences);
    } on ApiException catch (error) {
      _errorMessage = error.message;
    } catch (_) {
      _errorMessage = 'Unable to load profile from backend.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateProfileInfo({
    required String name,
    required String subtitle,
    required int monthlyReferenceDay,
    double? monthlyIncome,
  }) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      return false;
    }
    final clampedDay = monthlyReferenceDay.clamp(1, 28);
    final resolvedSubtitle = subtitle.trim();
    final resolvedIncome = monthlyIncome != null
        ? (monthlyIncome < 0 ? 0.0 : monthlyIncome)
        : _profile.monthlyIncome;

    final repo = _repository;
    if (repo == null) {
      _profile = _profile.copyWith(
        name: trimmedName,
        subtitle: resolvedSubtitle.isEmpty
            ? _profile.subtitle
            : resolvedSubtitle,
        monthlyReferenceDay: clampedDay,
        monthlyIncome: resolvedIncome,
      );
      notifyListeners();
      return true;
    }

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _profile = await repo.updateProfile(
        name: trimmedName,
        subtitle: resolvedSubtitle,
        monthlyReferenceDay: clampedDay,
        monthlyIncome: resolvedIncome,
      );
      return true;
    } on ApiException catch (error) {
      _errorMessage = error.message;
      return false;
    } catch (_) {
      _errorMessage = 'Failed to update profile.';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> updateMonthlyIncome(double monthlyIncome) {
    return updateProfileInfo(
      name: _profile.name,
      subtitle: _profile.subtitle,
      monthlyReferenceDay: _profile.monthlyReferenceDay,
      monthlyIncome: monthlyIncome < 0 ? 0 : monthlyIncome,
    );
  }

  Future<bool> addHouseholdMember({
    required String name,
    String role = 'Familiar',
  }) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      return false;
    }
    final resolvedRole = role.trim().isEmpty ? 'Familiar' : role.trim();

    final repo = _repository;
    if (repo == null) {
      _profile = _profile.copyWith(
        members: [
          ..._profile.members,
          HouseholdMember(
            id: 'member_${_localMemberSeq++}',
            name: trimmedName,
            role: resolvedRole,
          ),
        ],
      );
      notifyListeners();
      return true;
    }

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final created = await repo.addPerson(
        name: trimmedName,
        role: resolvedRole,
      );
      _profile = _profile.copyWith(members: [..._profile.members, created]);
      return true;
    } on ApiException catch (error) {
      _errorMessage = error.message;
      return false;
    } catch (_) {
      _errorMessage = 'Failed to add person.';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> updateHouseholdMember({
    required String id,
    required String name,
    required String role,
  }) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      return false;
    }
    final resolvedRole = role.trim().isEmpty ? 'Familiar' : role.trim();

    final repo = _repository;
    if (repo == null) {
      _profile = _profile.copyWith(
        members: _profile.members
            .map(
              (m) => m.id == id
                  ? HouseholdMember(id: id, name: trimmedName, role: resolvedRole)
                  : m,
            )
            .toList(growable: false),
      );
      notifyListeners();
      return true;
    }

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updated = await repo.updatePerson(
        id: id,
        name: trimmedName,
        role: resolvedRole,
      );
      _profile = _profile.copyWith(
        members: _profile.members
            .map((m) => m.id == id ? updated : m)
            .toList(growable: false),
      );
      return true;
    } on ApiException catch (error) {
      _errorMessage = error.message;
      return false;
    } catch (_) {
      _errorMessage = 'Failed to update person.';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> removeHouseholdMember(String memberId) async {
    if (_profile.members.length <= 1) {
      return false;
    }

    final repo = _repository;
    if (repo == null) {
      _profile = _profile.copyWith(
        members: _profile.members
            .where((member) => member.id != memberId)
            .toList(growable: false),
      );
      notifyListeners();
      return true;
    }

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await repo.deletePerson(memberId);
      _profile = _profile.copyWith(
        members: _profile.members
            .where((member) => member.id != memberId)
            .toList(growable: false),
      );
      return true;
    } on ApiException catch (error) {
      _errorMessage = error.message;
      return false;
    } catch (_) {
      _errorMessage = 'Failed to remove person.';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> _applyPreferences(AppPreferences nextPrefs) async {
    final previous = _profile.preferences;
    _profile = _profile.copyWith(preferences: nextPrefs);
    notifyListeners();
    await _saveLocalPreferences(nextPrefs);

    final repo = _repository;
    if (repo == null) {
      return true;
    }

    try {
      final synced = await repo.updatePreferences(nextPrefs);
      _profile = _profile.copyWith(preferences: synced);
      _errorMessage = null;
      notifyListeners();
      return true;
    } on ApiException catch (error) {
      _errorMessage = error.message;
      // Keep local language/theme active even if backend is temporarily offline.
      if (previous.languageCode == nextPrefs.languageCode &&
          previous.themeMode == nextPrefs.themeMode) {
        _profile = _profile.copyWith(preferences: previous);
      }
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage = 'Failed to sync preferences.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> setLanguage(String languageCode) {
    final normalized = languageCode == 'en' ? 'en' : 'pt';
    return _applyPreferences(
      _profile.preferences.copyWith(languageCode: normalized),
    );
  }

  Future<bool> setThemeMode(ThemeMode themeMode) {
    return _applyPreferences(
      _profile.preferences.copyWith(themeMode: themeMode),
    );
  }

  Future<bool> setCurrency({required String code, required String symbol}) {
    return _applyPreferences(
      _profile.preferences.copyWith(
        currencyCode: code,
        currencySymbol: symbol,
      ),
    );
  }

  Future<bool> updateNotifications(NotificationPreferences notifications) {
    return _applyPreferences(
      _profile.preferences.copyWith(notifications: notifications),
    );
  }

  Future<bool> toggleShowPercentages(bool value) {
    return _applyPreferences(
      _profile.preferences.copyWith(showPercentages: value),
    );
  }

  Future<bool> toggleCompactCategoryCards(bool value) {
    return _applyPreferences(
      _profile.preferences.copyWith(compactCategoryCards: value),
    );
  }

  Future<bool> deleteAllUserData() async {
    final preservedThemeMode = _profile.preferences.themeMode;
    final repo = _repository;
    if (repo == null) {
      final resetProfile = const DemoProfileService().loadInitialProfile();
      _profile = resetProfile.copyWith(
        preferences: resetProfile.preferences.copyWith(
          themeMode: preservedThemeMode,
        ),
      );
      await _saveLocalPreferences(_profile.preferences);
      notifyListeners();
      return true;
    }

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await repo.deleteAllUserData();
      final reloaded = await repo.loadProfileBundle();
      _profile = reloaded.copyWith(
        preferences: reloaded.preferences.copyWith(
          themeMode: preservedThemeMode,
        ),
      );
      await _saveLocalPreferences(_profile.preferences);
      return true;
    } on ApiException catch (error) {
      _errorMessage = error.message;
      return false;
    } catch (_) {
      _errorMessage = 'Failed to delete data.';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}
