class PlatModel {
  final int? id;
  final String nom;
  final String categorie;
  final String prixIndicatif;
  final String image;
  final String description;

  const PlatModel({
    this.id,
    required this.nom,
    required this.categorie,
    required this.prixIndicatif,
    required this.image,
    required this.description,
  });

  factory PlatModel.fromJson(Map<String, dynamic> json) {
    return PlatModel(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? ''),
      nom: json['name']?.toString() ?? '',
      categorie: json['category']?.toString() ?? '',
      prixIndicatif: json['indicative_price']?.toString() ?? '0',
      image: json['image_url']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
    );
  }
}