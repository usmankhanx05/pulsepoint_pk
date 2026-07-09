import 'dart:io';

import 'package:flutter/material.dart';
import '../services/supabase_service.dart';
import '../models/user_models.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthProvider extends ChangeNotifier {
  AppUser? _user;
  bool _loading = false;
  String? _error;

  AppUser? get currentUser => _user;
  bool get isLoading => _loading;
  String? get error => _error;
  bool get isLoggedIn => _user != null;
  UserRole? get role => _user?.role;

  void _setLoading(bool v) {
    _loading = v;
    notifyListeners();
  }

  void _setError(String? e) {
    _error = e;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<void> restoreSession() async {
    final authUser = DB.currentAuthUser;
    if (authUser == null) return;
    try {
      final profile = await DB.getProfile(authUser.id);
      if (profile != null) {
        _user = AppUser.fromMap(profile);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('restoreSession: $e');
    }
  }

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _setError(null);
    try {
      final res = await DB.signIn(email, password);
      if (res.user != null) {
        final authUser = res.user!;
        Map<String, dynamic>? profile;
        for (int attempt = 0; attempt < 3; attempt++) {
          try {
            profile = await DB.getProfile(authUser.id);
            if (profile != null) break;
          } catch (e) {
            debugPrint('getProfile attempt $attempt: $e');
          }
          if (attempt < 2)
            await Future.delayed(const Duration(milliseconds: 500));
        }
        if (profile != null) {
          _user = AppUser.fromMap(profile);
        } else {

          //first Data profile

          final meta = authUser.userMetadata ?? {};
          final role = UserRole.values.firstWhere(
              (r) => r.name == (meta['role']?.toString() ?? 'patient'),
              orElse: () => UserRole.patient);
          _user = AppUser(
            id: authUser.id,
            name: meta['name']?.toString() ?? email.split('@').first,
            email: authUser.email ?? email,
            phone: meta['phone']?.toString() ?? '',
            city: '',
            role: role,
            createdAt: DateTime.now(),
          );
          try {
            await DB.updateProfile(authUser.id, {
              'name': _user!.name,
              'email': _user!.email,
              'phone': _user!.phone,
              'role': _user!.role.name,
              'city': '',
              'avatar_url': '',
            });
          } catch (e) {
            debugPrint('auto-create profile: $e');
          }
        }
        _setLoading(false);
        return true;
      }
      _setError('Login failed. Please check your credentials.');
    } catch (e) {
      _setError(_friendly(e.toString()));
    }
    _setLoading(false);
    return false;
  }

  Future<bool> signUp(String name, String email, String phone, String password,
      UserRole role) async {
    _setLoading(true);
    _setError(null);
    try {
      final res = await DB.signUp(email, password, name, phone, role);
      if (res.user != null) {
        _user = AppUser(
          id: res.user!.id,
          name: name.trim(),
          email: email.trim(),
          phone: phone.trim(),
          role: role,
          city: '',
          createdAt: DateTime.now(),
        );
        _setLoading(false);
        return true;
      }
      _setError('Sign up failed. Try again.');
    } catch (e) {
      _setError(_friendly(e.toString()));
    }
    _setLoading(false);
    return false;
  }

  Future<void> updateProfile(String name, String phone, String city,
      {String? avatarUrl}) async {
    if (_user == null) return;
    _user!.name = name;
    _user!.phone = phone;
    _user!.city = city;
    if (avatarUrl != null) _user!.avatarUrl = avatarUrl;
    notifyListeners();
    try {
      await DB.updateProfile(_user!.id, {
        'name': name,
        'phone': phone,
        'city': city,
        if (avatarUrl != null) 'avatar_url': avatarUrl,
      });
    } catch (e) {
      debugPrint('updateProfile: $e');
    }
  }

  Future<String?> uploadAndSaveAvatar(File file) async {
    if (_user == null) return null;
    final url = await DB.uploadAvatar(_user!.id, file);
    if (url != null) {
      await updateProfile(_user!.name, _user!.phone, _user!.city,
          avatarUrl: url);
    }
    return url;
  }

  Future<void> sendPasswordReset(String email) async {
    try {
      await DB.resetPassword(email);
    } catch (e) {
      debugPrint('reset: $e');
    }
  }

  Future<void> logout() async {
    try {
      await DB.signOut();
    } catch (_) {}
    _user = null;
    notifyListeners();
  }

  String _friendly(String e) {
    final lower = e.toLowerCase();
    if (lower.contains('invalid login credentials') ||
        lower.contains('invalid_credentials') ||
        lower.contains('invalid login') ||
        lower.contains('wrong password') ||
        lower.contains('user not found') ||
        lower.contains('invalid_grant')) return 'Invalid email or password.';
    if (lower.contains('email not confirmed') ||
        lower.contains('not_confirmed'))
      return 'Email not confirmed. Check your inbox and click the confirmation link.';
    if (lower.contains('already registered') ||
        lower.contains('user_already_exists'))
      return 'This email is already registered. Please log in instead.';
    if (lower.contains('network') || lower.contains('socketexception'))
      return 'Network error. Check your internet connection.';
    if (lower.contains('weak_password'))
      return 'Password too weak. Use at least 6 characters.';
    if (lower.contains('rate limit'))
      return 'Too many attempts. Please wait a moment and try again.';
    if (lower.contains('invalid email')) return 'Invalid email address.';
    return 'Authentication failed. Please check your credentials and try again.';
  }
}
