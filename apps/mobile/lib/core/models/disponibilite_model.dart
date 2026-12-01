class DisponibiliteModel {
  final int id;
  final int terrainId;
  final String jourSemaine;
  final String heureDebut;
  final String heureFin;
  final String dateDebut;
  final String dateFin;
  final String statut;
  final String? nomTerrain;

  const DisponibiliteModel({
    required this.id,
    required this.terrainId,
    required this.jourSemaine,
    required this.heureDebut,
    required this.heureFin,
    required this.dateDebut,
    required this.dateFin,
    required this.statut,
    this.nomTerrain,
  });

  factory DisponibiliteModel.fromJson(Map<String, dynamic> json) {
    return DisponibiliteModel(
      id: json['id'],
      terrainId: json['terrainId'] ?? 0,
      jourSemaine: json['jourSemaine'] ?? '',
      heureDebut: json['heureDebut'] ?? '',
      heureFin: json['heureFin'] ?? '',
      dateDebut: json['dateDebut'] ?? '',
      dateFin: json['dateFin'] ?? '',
      statut: json['statut'] ?? '',
      nomTerrain: json['nomTerrain'],
    );
  }

  static const _jourMap = {
    'MONDAY': 1, 'TUESDAY': 2, 'WEDNESDAY': 3,
    'THURSDAY': 4, 'FRIDAY': 5, 'SATURDAY': 6, 'SUNDAY': 7,
  };

  int get weekday => _jourMap[jourSemaine] ?? 1;

  DisponibiliteModel copyWith({String? statut}) {
    return DisponibiliteModel(
      id: id,
      terrainId: terrainId,
      jourSemaine: jourSemaine,
      heureDebut: heureDebut,
      heureFin: heureFin,
      dateDebut: dateDebut,
      dateFin: dateFin,
      statut: statut ?? this.statut,
      nomTerrain: nomTerrain,
    );
  }
}
