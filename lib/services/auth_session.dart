import 'package:shared_preferences/shared_preferences.dart';

class AuthSession {
  static final AuthSession _instance = AuthSession._internal();

  factory AuthSession() {
    return _instance;
  }

  AuthSession._internal();

  late SharedPreferences _prefs;
  String? _currentUser;
  String? _currentRole;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _loadSession();
  }

  void _loadSession() {
    _currentUser = _prefs.getString('current_user');
    _currentRole = _prefs.getString('current_role');
  }

  Future<void> saveSession(String username, String role) async {
    _currentUser = username;
    _currentRole = role;
    await _prefs.setString('current_user', username);
    await _prefs.setString('current_role', role);
  }

  Future<void> clearSession() async {
    _currentUser = null;
    _currentRole = null;
    await _prefs.remove('current_user');
    await _prefs.remove('current_role');
  }

  String? get currentUser => _currentUser;
  String? get currentRole => _currentRole;
  bool get isLoggedIn => _currentUser != null;
  bool get isAdmin => _currentRole == 'admin';
}