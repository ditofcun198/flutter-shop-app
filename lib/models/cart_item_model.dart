class CartItem {
  final int id;
  final String productId;
  final String name;
  final String imageUrl;
  final double price;
  int quantity;
  double get totalPrice => price * quantity;

  CartItem({
    required this.id,
    required this.productId,
    required this.name,
    required this.imageUrl,
    required this.price,
    this.quantity = 1,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'productId': productId,
    'name': name,
    'imageUrl': imageUrl,
    'price': price,
    'quantity': quantity,
  };

  factory CartItem.fromMap(Map<String, dynamic> map) => CartItem(
    id: map['id'],
    productId: map['productId'],
    name: map['name'],
    imageUrl: map['imageUrl'],
    price: map['price'],
    quantity: map['quantity'],
  );

  CartItem copyWith({
    int? id,
    String? productId,
    String? name,
    String? imageUrl,
    double? price,
    int? quantity,
  }) {
    return CartItem(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      name: name ?? this.name,
      imageUrl: imageUrl ?? this.imageUrl,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
    );
  }
}