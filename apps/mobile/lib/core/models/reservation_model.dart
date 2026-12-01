class ReservationModel {
  final int? id;
  final int terrainId;
  final String dateReservation;
  final String heureDebut;
  final String heureFin;
  final String? nomTerrain;
  final String? localisationTerrain;
  final int? clientId;
  final String? nomClient;
  final double? prixHeure;
  final double? montantTotal;
  final String? statut;
  final bool paiementEffectue;

  const ReservationModel({
    this.id,
    required this.terrainId,
    required this.dateReservation,
    required this.heureDebut,
    required this.heureFin,
    this.nomTerrain,
    this.localisationTerrain,
    this.clientId,
    this.nomClient,
    this.prixHeure,
    this.montantTotal,
    this.statut,
    this.paiementEffectue = false,
  });

  // Pour envoyer au backend
  Map<String, dynamic> toJson() {
    return {
      'terrainId': terrainId,
      'dateReservation': dateReservation,
      'heureDebut': heureDebut,
      'heureFin': heureFin,
    };
  }

  // Pour recevoir du backend
  factory ReservationModel.fromJson(Map<String, dynamic> json) {
    return ReservationModel(
      id: (json['id'] as num?)?.toInt(),
      terrainId: (json['terrainId'] as num?)?.toInt() ?? 0,
      dateReservation: json['dateReservation'] ?? '',
      heureDebut: json['heureDebut'] ?? '',
      heureFin: json['heureFin'] ?? '',
      nomTerrain: json['nomTerrain'],
      localisationTerrain: json['localisationTerrain'],
      clientId: (json['clientId'] as num?)?.toInt(),
      nomClient: json['nomClient'],
      prixHeure: json['prixHeure'] != null
          ? (json['prixHeure'] as num).toDouble()
          : null,
      montantTotal: json['montantTotal'] != null
          ? (json['montantTotal'] as num).toDouble()
          : null,
      statut: json['statut'],
      paiementEffectue: json['paiementEffectue'] == true,
    );
  }
}
