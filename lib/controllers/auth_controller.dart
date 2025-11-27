import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class AuthController extends ChangeNotifier {
  final Box<User> _userBox = Hive.box<User>('users');
  bool _isLoggedIn = false;
  String _currentUsername = "";

  bool get isLoggedIn => _isLoggedIn;
  String get currentUsername => _currentUsername;

  // Cek session saat aplikasi dibuka
  Future<void> checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    _isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    _currentUsername = prefs.getString('username') ?? "";
    notifyListeners();
  }

  // Register: Simpan ke Hive
  Future<String> register(String username, String password) async {
    if (_userBox.values.any((user) => user.username == username)) {
      return "Username sudah ada!";
    }
    final newUser = User(username: username, password: password);
    await _userBox.add(newUser);
    return "Berhasil Register!";
  }

  // Login: Cek Hive + Set SharedPrefs
  Future<bool> login(String username, String password) async {
    try {
      final user = _userBox.values.firstWhere(
        (u) => u.username == username && u.password == password,
      );
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', true);
      await prefs.setString('username', user.username);
      
      _isLoggedIn = true;
      _currentUsername = user.username;
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    _isLoggedIn = false;
    _currentUsername = "";
    notifyListeners();
  }
}