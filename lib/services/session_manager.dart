class SessionManager {
  static bool _loggedIn = false;

  static void login() => _loggedIn = true;
  static void logout() => _loggedIn = false;
  static bool get isLoggedIn => _loggedIn;
}