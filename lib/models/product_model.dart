class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final double? discountPrice;
  final String category;
  final List<String> images;
  final int stock;
  final double rating;
  final int soldCount;
  final String? brand;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    this.discountPrice,
    required this.category,
    required this.images,
    required this.stock,
    this.rating = 0,
    this.soldCount = 0,
    this.brand,
  });

  double get finalPrice => discountPrice ?? price;
  bool get hasDiscount => discountPrice != null && discountPrice! < price;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'price': price,
    'discountPrice': discountPrice,
    'category': category,
    'images': images.join(','),
    'stock': stock,
    'rating': rating,
    'soldCount': soldCount,
    'brand': brand,
  };

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: json['id'],
    name: json['name'],
    description: json['description'],
    price: json['price'],
    discountPrice: json['discountPrice'],
    category: json['category'],
    images: json['images'] is String
        ? (json['images'] as String).split(',')
        : List<String>.from(json['images']),
    stock: json['stock'],
    rating: (json['rating'] ?? 0).toDouble(),
    soldCount: json['soldCount'] ?? 0,
    brand: json['brand'],
  );
}