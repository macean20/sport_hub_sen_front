class DisponibiliteCoachModel {
  final int id;
  final String jourSemaine; // "SUNDAY", "MONDAY", etc.
  final String dateDebut;
  final String dateFin;
  final String heureDebut;
  final String heureFin;
  final String statut;

  const DisponibiliteCoachModel({
    required this.id,
    required this.jourSemaine,
    required this.dateDebut,
    required this.dateFin,
    required this.heureDebut,
    required this.heureFin,
    required this.statut,
  });

  factory DisponibiliteCoachModel.fromJson(Map<String, dynamic> json) {
    return DisponibiliteCoachModel(
      id: json['id'],
      jourSemaine: json['jourSemaine'] ?? '',
      dateDebut: json['dateDebut'] ?? '',
      dateFin: json['dateFin'] ?? '',
      heureDebut: json['heureDebut'] ?? '',
      heureFin: json['heureFin'] ?? '',
      statut: json['statut'] ?? '',
    );
  }

  // Convertit "SUNDAY" → 7, "MONDAY" → 1, etc. (format Dart weekday)
  int get weekday {
    const map = {
      'MONDAY': 1, 'TUESDAY': 2, 'WEDNESDAY': 3,
      'THURSDAY': 4, 'FRIDAY': 5, 'SATURDAY': 6, 'SUNDAY': 7,
    };
    return map[jourSemaine] ?? 0;
  }
}