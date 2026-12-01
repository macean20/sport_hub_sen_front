import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/user_model.dart';

class AuthNotifier extends Notifier<UserModel?> {
  static const _sessionKey = 'sporthub_user_session';
  static const _storage = FlutterSecureStorage();

  @override
  UserModel? build() => null;

  void login(UserModel user) {
    state = user;
    unawaited(_saveSession(user));
  }

  void logout() {
    state = null;
    unawaited(_clearSession());
  }

  void updateProfile({
    required String prenom,
    required String nom,
    required String email,
    String? imageUrl,
  }) {
    final currentUser = state;
    if (currentUser == null) return;

    final updatedUser = currentUser.copyWith(
      prenom: prenom,
      nom: nom,
      email: email,
      imageUrl: imageUrl,
    );
    state = updatedUser;
    unawaited(_saveSession(updatedUser));
  }

  Future<UserModel?> restoreSession() async {
    final raw = await _storage.read(key: _sessionKey);
    if (raw == null || raw.isEmpty) return null;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;

      final user = UserModel.fromJson(decoded);
      if (user.token.isEmpty) {
        await _storage.delete(key: _sessionKey);
        return null;
      }

      state = user;
      return user;
    } catch (_) {
      await _storage.delete(key: _sessionKey);
      return null;
    }
  }

  bool get isAuthenticated => state != null;

  UserRole? get currentRole => state?.role;

  Future<void> _saveSession(UserModel user) async {
    await _storage.write(
      key: _sessionKey,
      value: jsonEncode(user.toJson()),
    );
  }

  Future<void> _clearSession() async {
    await _storage.delete(key: _sessionKey);
  }
}

final authProvider = NotifierProvider<AuthNotifier, UserModel?>(
  () => AuthNotifier(),
);
