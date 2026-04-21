class Product {
  final int id;
  final String title;
  final double price;
  final String description;
  final String category;
  final double rating;
  final int stock;
  final String thumbnail;
  final List<String> images;
  bool isFavorite;

  Product({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.category,
    required this.rating,
    required this.stock,
    required this.thumbnail,
    required this.images,
    this.isFavorite = false,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      description: json['description'] ?? '',
      category: json['category'] ?? '',
      rating: (json['rating'] ?? 0).toDouble(),
      stock: json['stock'] ?? 0,
      thumbnail: json['thumbnail'] ?? '',
      images: List<String>.from(json['images'] ?? []),
      isFavorite: json['isFavorite'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'price': price,
      'description': description,
      'category': category,
      'rating': rating,
      'stock': stock,
      'thumbnail': thumbnail,
      'images': images,
      'isFavorite': isFavorite,
    };
  }

  Product copyWith({bool? isFavorite}) {
    return Product(
      id: id,
      title: title,
      price: price,
      description: description,
      category: category,
      rating: rating,
      stock: stock,
      thumbnail: thumbnail,
      images: images,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
