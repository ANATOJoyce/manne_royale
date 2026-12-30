class MealModel {
  final Object? id;
  final Object? manneId;
  final String name;
  final String category;
  final String? description;
  final List<dynamic> ingredients;
  final num? indicativePrice;
  final String? imageUrl;
  final bool isAvailable;

  const MealModel({
    this.id,
    this.manneId,
    required this.name,
    required this.category,
    this.description,
    this.ingredients = const [],
    this.indicativePrice,
    this.imageUrl,
    required this.isAvailable,
  });

  factory MealModel.fromJson(Map<String, dynamic> json) {
    return MealModel(
      id: json['id'],
      manneId: json['manne_id'],
      name: json['name']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      description: json['description']?.toString(),
      ingredients: json['ingredients'] is List
          ? List<dynamic>.from(json['ingredients'])
          : [],
      indicativePrice: json['indicative_price'] as num?,
      imageUrl: json['image_url']?.toString(),
      isAvailable: json['is_available'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'manne_id': manneId,
    'name': name,
    'category': category,
    'description': description,
    'ingredients': ingredients,
    'indicative_price': indicativePrice,
    'image_url': imageUrl,
    'is_available': isAvailable,
  };
}
