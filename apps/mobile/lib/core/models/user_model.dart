enum UserRole { CLIENT, COACH, GESTIONNAIRE }

class UserModel {
  final int id;
  final String nom;
  final String prenom;
  final String email;
  final UserRole role;
  final String token;
  final String? imageUrl;

  const UserModel({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.email,
    required this.role,
    required this.token,
    this.imageUrl,
  });

  // Convertit la réponse JSON du backend en UserModel Flutter
  // Quand le backend répond, il envoie du JSON, cette méthode le transforme en objet Dart
  factory UserModel.fromJson(Map<String, dynamic> json) {
    final roleValue = (json['role'] ?? '')
        .toString()
        .toUpperCase()
        .replaceFirst('ROLE_', '');
    final tokenValue = (json['token'] ?? json['accessToken'] ?? '')
        .toString()
        .replaceFirst(RegExp(r'^Bearer\s+', caseSensitive: false), '');
    return UserModel(
      id: _readInt(json['userId']) ?? _readInt(json['id']) ?? 0,
      nom: json['nom']?.toString() ?? '',
      prenom: json['prenom']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      token: tokenValue,
      imageUrl: json['imageUrl']?.toString(),
      role: UserRole.values.firstWhere(
        (r) => r.name == roleValue,
        orElse: () => UserRole.CLIENT,
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': id,
      'nom': nom,
      'prenom': prenom,
      'email': email,
      'token': token,
      'role': role.name,
    };
  }

  UserModel copyWith({
    int? id,
    String? nom,
    String? prenom,
    String? email,
    UserRole? role,
    String? token,
    String? imageUrl,
  }) {
    return UserModel(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      prenom: prenom ?? this.prenom,
      email: email ?? this.email,
      role: role ?? this.role,
      token: token ?? this.token,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}

int? _readInt(dynamic value) {
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '');
}

class RegisterRequest {
  final String nom;
  final String prenom;
  final String email;
  final String motDePasse;
  final String telephone;
  final UserRole role;
  final double? tarif;
  final String? description;
  final String? experience;
  final String? adresseSalle;
  final String? adresse;
  final String? ville;
  final String? matricule;

  const RegisterRequest({
    required this.nom,
    required this.prenom,
    required this.email,
    required this.motDePasse,
    required this.telephone,
    required this.role,
    this.tarif,
    this.description,
    this.experience,
    this.adresseSalle,
    this.adresse,
    this.ville,
    this.matricule,
  });

  Map<String, dynamic> toJson() {
    return {
      'nom': nom,
      'prenom': prenom,
      'email': email,
      'motDePasse': motDePasse,
      'telephone': telephone,
      'role': role.name,
      if (tarif != null) 'tarif': tarif,
      if (description != null && description!.isNotEmpty)
        'description': description,
      if (experience != null && experience!.isNotEmpty)
        'experience': experience,
      if (adresseSalle != null && adresseSalle!.isNotEmpty)
        'adresseSalle': adresseSalle,
      if (adresse != null && adresse!.isNotEmpty) 'adresse': adresse,
      if (ville != null && ville!.isNotEmpty) 'ville': ville,
      if (matricule != null && matricule!.isNotEmpty) 'matricule': matricule,
    };
  }
}

class LoginRequest {
  final String email;
  final String motDePasse;

  const LoginRequest({required this.email, required this.motDePasse});

  Map<String, dynamic> toJson() {
    return {'email': email, 'motDePasse': motDePasse};
  }
}
