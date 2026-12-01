// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import '../models/user_model.dart';

// // Notifier<UserModel?> gère un état qui peut être un UserModel ou null
// class AuthNotifier extends Notifier<UserModel?> {
//   // Au démarrage personne n'est connecté → null
//   @override
//   UserModel? build() => null;

//   // Appelée après un login ou register réussi
//   void login(UserModel user) {
//     state = user;
//   }

//   // Appelée quand l'utilisateur se déconnecte
//   void logout() {
//     state = null;
//   }

//   // Indique si quelqu'un est connecté
//   bool get isAuthenticated => state != null;

//   // Retourne le rôle de l'utilisateur connecté
//   UserRole? get currentRole => state?.role;
// }

// // Le provider global
// final authProvider = NotifierProvider<AuthNotifier, UserModel?>(
//   () => AuthNotifier(),
// );

import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';

class AuthNotifier extends Notifier<UserModel?> {
  static const _sessionKey = 'sporthub_user_session';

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
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_sessionKey);
    if (raw == null || raw.isEmpty) return null;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;

      final user = UserModel.fromJson(decoded);
      if (user.token.isEmpty) {
        await prefs.remove(_sessionKey);
        return null;
      }

      state = user;
      return user;
    } catch (_) {
      await prefs.remove(_sessionKey);
      return null;
    }
  }

  bool get isAuthenticated => state != null;

  UserRole? get currentRole => state?.role;

  Future<void> _saveSession(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, jsonEncode(user.toJson()));
  }

  Future<void> _clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
  }
}

final authProvider = NotifierProvider<AuthNotifier, UserModel?>(
  () => AuthNotifier(),
);
