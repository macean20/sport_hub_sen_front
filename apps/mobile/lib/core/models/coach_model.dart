class CoachModel {
  final int id;
  final String nom;
  final String prenom;
  final String email;
  final String telephone;
  final String description;
  final String experience;
  final double tarif;
  final String adresseSalle;
  final double noteMoyenne;
  final String? imageUrl;

  const CoachModel({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.email,
    required this.telephone,
    required this.description,
    required this.experience,
    required this.tarif,
    required this.adresseSalle,
    required this.noteMoyenne,
    this.imageUrl,
  });

  // factory CoachModel.fromJson(Map<String, dynamic> json) {
  //   return CoachModel(
  //     id: json['id'],
  //     nom: json['nom'],
  //     prenom: json['prenom'],
  //     email: json['email'],
  //     telephone: json['telephone'],
  //     description: json['description'] ?? '',
  //     experience: json['experience'] ?? '',
  //     tarif: (json['tarif'] as num).toDouble(),
  //     adresseSalle: json['adresseSalle'] ?? '',
  //     noteMoyenne: (json['noteMoyenne'] as num).toDouble(),
  //     imageUrl: json['imageUrl'],
  //   );
  // }
  factory CoachModel.fromJson(Map<String, dynamic> json) {
    return CoachModel(
      id: json['id'],
      nom: json['nom'] ?? '',
      prenom: json['prenom'] ?? '',
      email: json['email'] ?? '',
      telephone: json['telephone'] ?? '',
      description: json['description'] ?? 'Aucune description',
      experience: json['experience'] ?? 'Non renseignée',
      tarif: json['tarif'] != null ? (json['tarif'] as num).toDouble() : 0.0,
      adresseSalle: json['adresseSalle'] ?? 'Non renseignée',
      noteMoyenne: json['noteMoyenne'] != null
          ? (json['noteMoyenne'] as num).toDouble()
          : 0.0,
      imageUrl: json['imageUrl'],
    );
  }
}

// class SeanceModel {
//   final int? id;
//   final int coachId;
//   final String dateSeance;
//   final String heureDebut;
//   final String heureFin;

//   const SeanceModel({
//     this.id,
//     required this.coachId,
//     required this.dateSeance,
//     required this.heureDebut,
//     required this.heureFin,
//   });

//   Map<String, dynamic> toJson() {
//     return {
//       'coachId': coachId,
//       'dateSeance': dateSeance,
//       'heureDebut': heureDebut,
//       'heureFin': heureFin,
//     };
//   }

//   factory SeanceModel.fromJson(Map<String, dynamic> json) {
//     return SeanceModel(
//       id: json['id'],
//       coachId: json['coachId'] ?? 0,
//       dateSeance: json['dateSeance'] ?? '',
//       heureDebut: json['heureDebut'] ?? '',
//       heureFin: json['heureFin'] ?? '',
//     );
//   }
// }

// class SeanceModel {
//   final int? id;
//   final int coachId;
//   final String dateSeance;
//   final String heureDebut;
//   final String heureFin;
//   // Champs ajoutés — renvoyés par le back mais pas encore lus
//   final String? nomClient;
//   final double? montant;
//   final String? statut;

//   const SeanceModel({
//     this.id,
//     required this.coachId,
//     required this.dateSeance,
//     required this.heureDebut,
//     required this.heureFin,
//     this.nomClient,
//     this.montant,
//     this.statut,
//   });

//   Map<String, dynamic> toJson() {
//     return {
//       'coachId': coachId,
//       'dateSeance': dateSeance,
//       'heureDebut': heureDebut,
//       'heureFin': heureFin,
//     };
//   }

//   factory SeanceModel.fromJson(Map<String, dynamic> json) {
//     return SeanceModel(
//       id: json['id'],
//       coachId: json['coachId'] ?? 0,
//       dateSeance: json['dateSeance'] ?? '',
//       heureDebut: json['heureDebut'] ?? '',
//       heureFin: json['heureFin'] ?? '',
//       // Nouveaux champs
//       nomClient: json['nomClient'],
//       montant: json['montant'] != null ? (json['montant'] as num).toDouble() : null,
//       statut: json['statut'],
//     );
//   }
// }

class SeanceModel {
  final int? id;
  final int coachId;
  final String dateSeance;
  final String heureDebut;
  final String heureFin;
  final String? nomCoach;

  // Champs renvoyés par le backend
  final String? nomClient;
  final double? montant;
  final String? statut;

  const SeanceModel({
    this.id,
    required this.coachId,
    required this.dateSeance,
    required this.heureDebut,
    required this.heureFin,
    this.nomClient,
    this.montant,
    this.statut,
    this.nomCoach,
  });

  Map<String, dynamic> toJson() {
    return {
      'coachId': coachId,
      'dateSeance': dateSeance,
      'heureDebut': heureDebut,
      'heureFin': heureFin,
    };
  }

  factory SeanceModel.fromJson(Map<String, dynamic> json) {
    return SeanceModel(
      id: json['id'],
      coachId: json['coachId'] ?? 0,
      dateSeance: json['dateSeance'] ?? '',
      heureDebut: json['heureDebut'] ?? '',
      heureFin: json['heureFin'] ?? '',
      nomClient: json['nomClient'],
      montant: json['montant'] != null
          ? (json['montant'] as num).toDouble()
          : null,
      statut: json['statut'],
      nomCoach: json['nomCoach'],
    );
  }

  // Getters utilitaires
  bool get isConfirmee => statut == 'CONFIRMEE';

  bool get isAnnulee => statut == 'ANNULEE';

  bool get isEnAttente =>
      statut != 'CONFIRMEE' && statut != 'ANNULEE' && statut != 'REFUSEE';
}
