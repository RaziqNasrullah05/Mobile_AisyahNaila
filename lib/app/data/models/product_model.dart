class ProductModel {
  final int? id;
  final String name;
  final double price;
  final int stock;
  final String description;
  final String? image; // path absolut file lokal (bukan URL)
  final double rating; // mock rating, disimpan supaya konsisten tiap dibuka
  final int categoryId;

  ProductModel({
    this.id,
    required this.name,
    required this.price,
    required this.stock,
    required this.description,
    this.image,
    this.rating = 0,
    required this.categoryId,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'price': price,
      'stock': stock,
      'description': description,
      'image': image,
      'rating': rating,
      'category_id': categoryId,
    };
  }

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: map['id'],
      name: map['name'] ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0,
      stock: map['stock'] ?? 0,
      description: map['description'] ?? '',
      image: map['image'],
      rating: (map['rating'] as num?)?.toDouble() ?? 0,
      categoryId: map['category_id'] ?? 0,
    );
  }
}
