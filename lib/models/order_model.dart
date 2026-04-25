import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class Order {
  final String id;
  final String userId;
  final double totalAmount;
  final OrderStatus status;
  final String address;
  final String paymentMethod;
  final DateTime createdAt;
  final int pointsUsed;
  final int pointsEarned;
  final List<OrderItem> items;

  Order({
    required this.id,
    required this.userId,
    required this.totalAmount,
    required this.status,
    required this.address,
    required this.paymentMethod,
    required this.createdAt,
    this.pointsUsed = 0,
    this.pointsEarned = 0,
    required this.items,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'totalAmount': totalAmount,
    'status': status.toString(),
    'address': address,
    'paymentMethod': paymentMethod,
    'createdAt': createdAt.toIso8601String(),
    'pointsUsed': pointsUsed,
    'pointsEarned': pointsEarned,
  };

  factory Order.fromJson(Map<String, dynamic> json) => Order(
    id: json['id'],
    userId: json['userId'],
    totalAmount: json['totalAmount'],
    status: OrderStatus.values.firstWhere(
          (e) => e.toString() == json['status'],
      orElse: () => OrderStatus.pending,
    ),
    address: json['address'],
    paymentMethod: json['paymentMethod'],
    createdAt: DateTime.parse(json['createdAt']),
    pointsUsed: json['pointsUsed'] ?? 0,
    pointsEarned: json['pointsEarned'] ?? 0,
    items: [],
  );
}

class OrderItem {
  final String productId;
  final String productName;
  final int quantity;
  final double price;
  final String imageUrl;

  OrderItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.price,
    required this.imageUrl,
  });

  Map<String, dynamic> toJson() => {
    'productId': productId,
    'productName': productName,
    'quantity': quantity,
    'price': price,
    'imageUrl': imageUrl,
  };

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
    productId: json['productId'],
    productName: json['productName'],
    quantity: json['quantity'],
    price: json['price'],
    imageUrl: json['imageUrl'],
  );
}

enum OrderStatus {
  pending,
  confirmed,
  processing,
  shipped,
  delivered,
  cancelled;

  String get displayName {
    switch (this) {
      case OrderStatus.pending:
        return 'Pending';
      case OrderStatus.confirmed:
        return 'Confirmed';
      case OrderStatus.processing:
        return 'Processing';
      case OrderStatus.shipped:
        return 'Shipped';
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }


  Color get color {
    switch (this) {
      case OrderStatus.pending:
        return Colors.orange;
      case OrderStatus.confirmed:
        return Colors.blue;
      case OrderStatus.processing:
        return Colors.purple;
      case OrderStatus.shipped:
        return Colors.cyan;
      case OrderStatus.delivered:
        return Colors.green;
      case OrderStatus.cancelled:
        return Colors.red;
    }
  }
}