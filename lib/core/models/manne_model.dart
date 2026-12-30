class ManneModel {
  final Object? id;
  final String name;
  final String category;
  final String? description;
  final num? indicativePrice;
  final num? bonus;
  final String? imageUrl;
  final String? status;

  const ManneModel({
    this.id,
    required this.name,
    required this.category,
    this.description,
    this.indicativePrice,
    this.bonus,
    this.imageUrl,
    this.status,
  });

  factory ManneModel.fromJson(Map<String, dynamic> json) {
    return ManneModel(
      id: json['id'],
      name: json['name']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      description: json['description']?.toString(),
      indicativePrice: json['indicative_price'] as num?,
      bonus: json['bonus'] as num?,
      imageUrl: json['image_url']?.toString(),
      status: json['status']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'category': category,
    'description': description,
    'indicative_price': indicativePrice,
    'bonus': bonus,
    'image_url': imageUrl,
    'status': status,
  };
}
