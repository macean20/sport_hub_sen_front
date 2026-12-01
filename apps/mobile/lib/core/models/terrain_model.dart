class TerrainModel {
  final int id;
  final String nom;
  final String localisation;
  final String type;
  final double prixHeure;
  final String description;
  final String? imageUrl;
  final int? gestionnaireId; // nouveau
  final double noteMoyenne; // nouveau

  const TerrainModel({
    required this.id,
    required this.nom,
    required this.localisation,
    required this.type,
    required this.prixHeure,
    required this.description,
    this.imageUrl,
    this.gestionnaireId,
    this.noteMoyenne = 0.0,
  });

  factory TerrainModel.fromJson(Map<String, dynamic> json) {
    return TerrainModel(
      id: json['id'],
      nom: json['nom'],
      localisation: json['localisation'],
      type: json['type'],
      prixHeure: (json['prixHeure'] as num).toDouble(),
      description: json['description'] ?? '',
      imageUrl: json['imageUrl'],
      gestionnaireId: json['gestionnaireId'],
      noteMoyenne: json['noteMoyenne'] != null
          ? (json['noteMoyenne'] as num).toDouble()
          : 0.0,
    );
  }
}
