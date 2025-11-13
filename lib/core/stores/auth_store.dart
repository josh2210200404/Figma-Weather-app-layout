import 'package:mobx/mobx.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthStore {
  final email = Observable('');
  final password = Observable('');
  final rememberMe = Observable(true);
  final isLoading = Observable(false);
  final isLoggedIn = Observable(false);
  final error = Observable<String?>(null);

  late final Action login;
  late final Action logout;
  late final Action loadFromPrefs;

  AuthStore() {
    login = Action(_login);
    logout = Action(_logout);
    loadFromPrefs = Action(_loadFromPrefs);
  }

  // Typed wrappers for UI integration
  Future<void> loadFromPrefsSafe() => _loadFromPrefs();
  Future<void> loginSafe() => _login();
  Future<void> logoutSafe() => _logout();
  void setEmailSafe(String v) => runInAction(() => email.value = v);
  void setPasswordSafe(String v) => runInAction(() => password.value = v);
  void setRememberSafe(bool v) => runInAction(() => rememberMe.value = v);

  Future<void> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedEmail = prefs.getString('auth_email') ?? '';
      final savedPassword = prefs.getString('auth_password') ?? '';
      final savedRemember = prefs.getBool('auth_remember') ?? true;
      final savedLoggedIn = prefs.getBool('auth_logged_in') ?? false;

      runInAction(() {
        email.value = savedEmail;
        password.value = savedPassword;
        rememberMe.value = savedRemember;
        isLoggedIn.value = savedLoggedIn;
      });
    } catch (e) {
      // If there's an error loading prefs, default to not logged in
      runInAction(() {
        isLoggedIn.value = false;
      });
    }
  }

  Future<void> _login() async {
    runInAction(() {
      isLoading.value = true;
      error.value = null;
    });

    try {
      // Fake email/password validation
      await Future.delayed(const Duration(milliseconds: 600));

      // More lenient validation for demo purposes
      if (email.value.isEmpty ||
          !email.value.contains('@') ||
          password.value.isEmpty) {
        runInAction(() {
          error.value = 'Please enter a valid email and password';
          isLoading.value = false;
        });
        return;
      }

      final prefs = await SharedPreferences.getInstance();
      runInAction(() {
        isLoggedIn.value = true;
      });

      // Save credentials if remember me is checked
      if (rememberMe.value) {
        await prefs.setString('auth_email', email.value);
        await prefs.setString('auth_password', password.value);
        await prefs.setBool('auth_remember', rememberMe.value);
      } else {
        // Clear saved credentials if remember me is unchecked
        await prefs.remove('auth_email');
        await prefs.remove('auth_password');
        await prefs.setBool('auth_remember', false);
      }

      // Always set logged in state
      await prefs.setBool('auth_logged_in', true);
    } catch (e) {
      runInAction(() {
        error.value = 'Login failed: ${e.toString()}';
      });
    } finally {
      runInAction(() {
        isLoading.value = false;
      });
    }
  }

  Future<void> _logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      runInAction(() {
        isLoggedIn.value = false;
        email.value = '';
        password.value = '';
      });
      await prefs.setBool('auth_logged_in', false);
    } catch (e) {
      // Even if there's an error clearing prefs, still log out locally
      runInAction(() {
        isLoggedIn.value = false;
      });
    }
  }
}
