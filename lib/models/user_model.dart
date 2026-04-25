class User {
  final String id;
  final String email;
  String name;
  String? avatarUrl;
  int points;
  String? phone;
  String? address;

  User({
    required this.id,
    required this.email,
    required this.name,
    this.avatarUrl,
    this.points = 0,
    this.phone,
    this.address,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'name': name,
    'avatarUrl': avatarUrl,
    'points': points,
    'phone': phone,
    'address': address,
  };

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'],
    email: json['email'],
    name: json['name'],
    avatarUrl: json['avatarUrl'],
    points: json['points'] ?? 0,
    phone: json['phone'],
    address: json['address'],
  );
}