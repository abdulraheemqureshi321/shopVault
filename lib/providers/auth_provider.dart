import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../config/constants.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _api = ApiService();
  UserModel? _user;
  bool _isLoading = false;
  bool _isLoggedIn = false;
  String _error = '';

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _isLoggedIn;
  bool get isAdmin => _user?.isAdmin ?? false;
  String get error => _error;

  Future<void> checkLoginStatus() async {
    final token = await _api.getToken();
    if (token != null) {
      await getProfile();
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = '';
    notifyListeners();

    final result = await _api.post(ApiConstants.login, body: {
      'email': email,
      'password': password,
    });

    _isLoading = false;
    if (result['success'] == true) {
      final data = result['data'];
      await _api.saveToken(data['token']);
      _user = UserModel.fromJson(data['user']);
      _isLoggedIn = true;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('onboarding_done', true);
      notifyListeners();
      return true;
    } else {
      _error = result['message'] ?? 'Login failed';
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String name, String email, String password) async {
    _isLoading = true;
    _error = '';
    notifyListeners();

    final result = await _api.post(ApiConstants.register, body: {
      'name': name,
      'email': email,
      'password': password,
    });

    _isLoading = false;
    if (result['success'] == true) {
      final data = result['data'];
      await _api.saveToken(data['token']);
      _user = UserModel.fromJson(data['user']);
      _isLoggedIn = true;
      notifyListeners();
      return true;
    } else {
      _error = result['message'] ?? 'Registration failed';
      notifyListeners();
      return false;
    }
  }

  Future<bool> forgotPassword(String email) async {
    _isLoading = true;
    _error = '';
    notifyListeners();

    final result = await _api.post(ApiConstants.forgotPassword, body: {'email': email});

    _isLoading = false;
    notifyListeners();
    return result['success'] == true;
  }

  Future<void> getProfile() async {
    final result = await _api.get(ApiConstants.profile, auth: true);
    if (result['success'] == true) {
      _user = UserModel.fromJson(result['data']['user']);
      _isLoggedIn = true;
    } else {
      _isLoggedIn = false;
      await _api.deleteToken();
    }
    notifyListeners();
  }

  Future<bool> updateProfile({String? name, String? phone}) async {
    _isLoading = true;
    notifyListeners();

    final body = <String, dynamic>{};
    if (name != null) body['name'] = name;
    if (phone != null) body['phone'] = phone;

    final result = await _api.put(ApiConstants.profile, body: body, auth: true);

    _isLoading = false;
    if (result['success'] == true) {
      _user = UserModel.fromJson(result['data']['user']);
    }
    notifyListeners();
    return result['success'] == true;
  }

  Future<void> logout() async {
    await _api.deleteToken();
    _user = null;
    _isLoggedIn = false;
    notifyListeners();
  }

  void clearError() {
    _error = '';
    notifyListeners();
  }
}
