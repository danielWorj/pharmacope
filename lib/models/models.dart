// ─── Maladie ───────────────────────────────────────────────
class Maladie {
  final int id;
  final String nom;
  final String description;
  final String? image; // nom du fichier dans assets/diseases/

  Maladie({
    required this.id,
    required this.nom,
    required this.description,
    this.image,
  });

  factory Maladie.fromJson(Map<String, dynamic> json) => Maladie(
        id: json['id'],
        nom: json['nom'] ?? '',
        description: json['description'] ?? '',
        image: json['image'],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'nom': nom,
        'description': description,
        'image': image,
      };
}

// ─── Plante ────────────────────────────────────────────────
class Plante {
  final int id;
  final String nom;
  final String description;
  final String? image; // nom du fichier dans assets/plants/
  final List<Maladie> maladies;

  Plante({
    required this.id,
    required this.nom,
    required this.description,
    this.image,
    this.maladies = const [],
  });

  factory Plante.fromJson(Map<String, dynamic> json) => Plante(
        id: json['id'],
        nom: json['nom'] ?? '',
        description: json['description'] ?? '',
        image: json['image'],
        maladies: (json['maladies'] as List<dynamic>? ?? [])
            .map((m) => Maladie.fromJson(m))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'nom': nom,
        'description': description,
        'image': image,
        'maladies': maladies.map((m) => m.toJson()).toList(),
      };
}

// ─── Résultat de détection ────────────────────────────────
class DetectionResult {
  final String nomScientifique;
  final String scoreConfiance;
  final List<String> nomsCommuns;
  final Plante? planteBd;
  final String message;

  DetectionResult({
    required this.nomScientifique,
    required this.scoreConfiance,
    required this.nomsCommuns,
    this.planteBd,
    required this.message,
  });

  factory DetectionResult.fromJson(Map<String, dynamic> json) {
    final detection = json['detection'] ?? {};
    return DetectionResult(
      nomScientifique: detection['nom_scientifique'] ?? '',
      scoreConfiance: detection['score_confiance'] ?? '',
      nomsCommuns: List<String>.from(detection['noms_communs'] ?? []),
      planteBd: json['plante_bd'] != null
          ? Plante.fromJson(json['plante_bd'])
          : null,
      message: json['message'] ?? '',
    );
  }
}
