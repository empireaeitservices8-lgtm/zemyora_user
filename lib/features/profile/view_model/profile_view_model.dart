import 'package:zemyora/helpers/sp_helper.dart';
import 'package:zemyora/providers/view_model.dart';
import 'package:zemyora/utils/sp_keys.dart' as sp_keys;

class ProfileViewModel extends ViewModel {
  String _userName = 'Zemyora Member';
  String _email = '';
  String _mobile = '';
  bool _notificationsEnabled = true;

  ProfileViewModel() {
    loadProfile();
  }

  String get userName => _userName;
  String get email => _email;
  String get mobile => _mobile;
  bool get notificationsEnabled => _notificationsEnabled;

  String get userInitials {
    final parts = _userName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'Z';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  String get subtitleContact {
    if (_email.isNotEmpty) return _email;
    if (_mobile.isNotEmpty) return _mobile;
    return 'Ayurveda & Holistic Care Member';
  }

  Future<void> loadProfile() async {
    final name = await SpHelper.getString(sp_keys.keyUserName);
    final email = await SpHelper.getString(sp_keys.keyEmail);
    final mobile = await SpHelper.getString(sp_keys.keyUseMobile);

    if (name != null && name.trim().isNotEmpty) {
      _userName = name.trim();
    }
    if (email != null && email.trim().isNotEmpty) {
      _email = email.trim();
    }
    if (mobile != null && mobile.trim().isNotEmpty) {
      _mobile = mobile.trim();
    }
    notifyListeners();
  }

  void toggleNotifications(bool value) {
    _notificationsEnabled = value;
    notifyListeners();
  }

  Future<void> logout() async {
    await SpHelper.clearAll();
  }
}
