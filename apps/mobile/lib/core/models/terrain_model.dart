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
      id: (json['id'] as num?)?.toInt() ?? 0,
      nom: json['nom'] as String? ?? '',
      localisation: json['localisation'] as String? ?? '',
      type: json['type'] as String? ?? '',
      prixHeure: (json['prixHeure'] as num?)?.toDouble() ?? 0.0,
      description: json['description'] as String? ?? '',
      imageUrl: json['imageUrl'] as String?,
      gestionnaireId: (json['gestionnaireId'] as num?)?.toInt(),
      noteMoyenne: (json['noteMoyenne'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
