import 'package:flutter/foundation.dart';
import 'package:zemyora/features/profile/model/membership_model.dart';
import 'package:zemyora/features/profile/model/user_profile_model.dart';
import 'package:zemyora/features/profile/repo/profile_repo.dart';
import 'package:zemyora/helpers/sp_helper.dart';
import 'package:zemyora/providers/view_model.dart';
import 'package:zemyora/utils/api_helper.dart';
import 'package:zemyora/utils/sp_keys.dart' as sp_keys;

export 'package:zemyora/features/profile/model/user_profile_model.dart';

/// ViewModel for Profile View Model in the Profile & Account Settings feature.
/// Uses APIs: GET /api/v1/accounts/me/, POST /api/v1/auth/logout/.
class ProfileViewModel extends ViewModel {
  final ProfileRepo _repo = ProfileRepo();

  UserProfileModel? _profile;
  CurrentMembershipModel? _currentMembership;
  String _userName = '';
  String _email = '';
  String _mobile = '';
  String _countryLanguageLabel = 'India · English';
  bool _isLoading = false;
  String? _errorMessage;
  bool _notificationsEnabled = true;

  ProfileViewModel({bool autoLoad = true}) {
    _loadCachedFirst();
    if (autoLoad) {
      loadProfile();
    }
  }

  UserProfileModel? get profile => _profile;
  CurrentMembershipModel? get currentMembership => _currentMembership;
  bool get hasActiveMembership =>
      _currentMembership?.active == true &&
      _currentMembership?.subscription != null;
  String get userName => _userName.isEmpty ? 'Zemyora Member' : _userName;
  String get avatarUrl => _profile?.avatarUrl ?? '';
  String get email => _email;
  String get mobile => _mobile;
  String get countryLanguageLabel => _countryLanguageLabel;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get notificationsEnabled => _notificationsEnabled;

  String get userInitials {
    final parts = userName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'Z';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  String get maskedContact {
    final raw = _mobile.trim();
    if (raw.length >= 4) {
      final last3 = raw.substring(raw.length - 3);
      final prefix = raw.startsWith('+') && raw.length > 10
          ? '${raw.substring(0, raw.length - 10)} '
          : '+91 ';
      return '$prefix••••• ••$last3';
    }
    if (_email.isNotEmpty) return _email;
    return '';
  }

  /// Handles loadCachedFirst by calling GET /api/v1/accounts/me/.
  Future<void> _loadCachedFirst() async {
    final name = await SpHelper.getString(sp_keys.keyUserName);
    final email = await SpHelper.getString(sp_keys.keyEmail);
    final mobile = await SpHelper.getString(sp_keys.keyUseMobile);

    if (name != null && name.trim().isNotEmpty && _userName.isEmpty) {
      _userName = name.trim();
    }
    if (email != null && email.trim().isNotEmpty && _email.isEmpty) {
      _email = email.trim();
    }
    if (mobile != null && mobile.trim().isNotEmpty && _mobile.isEmpty) {
      _mobile = mobile.trim();
    }
    notifyListeners();
  }

  /// Handles loadProfile by calling GET /api/v1/accounts/me/, POST /api/v1/auth/logout/.
  Future<void> loadProfile() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final fetched = await _repo.getProfile();
      _profile = fetched;
      if (fetched.fullName.isNotEmpty) _userName = fetched.fullName;
      if (fetched.email.isNotEmpty) _email = fetched.email;
      if (fetched.phoneE164.isNotEmpty) _mobile = fetched.phoneE164;
      _countryLanguageLabel = fetched.countryLanguageLabel;
    } catch (e) {
      _errorMessage = ApiHelper.extractError(
        e,
        fallback: 'Unable to load profile.',
      );
      debugPrint('ProfileViewModel.loadProfile error: $_errorMessage');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Handles toggleNotifications by calling POST /api/v1/auth/logout/.
  void toggleNotifications(bool value) {
    _notificationsEnabled = value;
    notifyListeners();
  }

  /// Checks GET /api/v1/memberships/current/ before navigating to Membership so
  /// active members go directly to MyMembershipScreen without flashing MembershipScreen.
  Future<CurrentMembershipModel?> checkCurrentMembership() async {
    _isLoading = true;
    notifyListeners();
    try {
      _currentMembership = await _repo.getCurrentMembership();
      return _currentMembership;
    } catch (_) {
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Handles logout by calling POST /api/v1/auth/logout/.
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();
    try {
      await _repo.logout();
    } catch (e) {
      debugPrint('ProfileViewModel.logout error: $e');
    } finally {
      await SpHelper.clearAll();
      _isLoading = false;
      notifyListeners();
    }
  }
}
