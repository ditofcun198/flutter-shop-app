import 'package:flutter/material.dart';
import 'package:doan_lttdd/models/order_model.dart';
import 'package:doan_lttdd/database/database_helper.dart';

class OrderProvider with ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  List<Order> _orders = [];
  bool _isLoading = false;

  List<Order> get orders => _orders;
  bool get isLoading => _isLoading;

  Future<void> loadOrders(String userId) async {
    _isLoading = true;
    notifyListeners();

    final ordersData = await _dbHelper.query(
      'orders',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'createdAt DESC',
    );

    _orders = [];
    for (var orderData in ordersData) {
      final itemsData = await _dbHelper.query(
        'order_items',
        where: 'orderId = ?',
        whereArgs: [orderData['id']],
      );

      final items = itemsData.map((item) => OrderItem(
        productId: item['productId'],
        productName: item['productName'],
        quantity: item['quantity'],
        price: item['price'],
        imageUrl: item['imageUrl'],
      )).toList();

      _orders.add(Order(
        id: orderData['id'],
        userId: orderData['userId'],
        totalAmount: orderData['totalAmount'],
        status: OrderStatus.values.firstWhere(
              (e) => e.toString() == orderData['status'],
        ),
        address: orderData['address'],
        paymentMethod: orderData['paymentMethod'],
        createdAt: DateTime.parse(orderData['createdAt']),
        pointsUsed: orderData['pointsUsed'],
        pointsEarned: orderData['pointsEarned'],
        items: items,
      ));
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> createOrder(Order order) async {
    await _dbHelper.insert('orders', {
      'id': order.id,
      'userId': order.userId,
      'totalAmount': order.totalAmount,
      'status': order.status.toString(),
      'address': order.address,
      'paymentMethod': order.paymentMethod,
      'createdAt': order.createdAt.toIso8601String(),
      'pointsUsed': order.pointsUsed,
      'pointsEarned': order.pointsEarned,
    });

    for (var item in order.items) {
      await _dbHelper.insert('order_items', {
        'orderId': order.id,
        'productId': item.productId,
        'productName': item.productName,
        'quantity': item.quantity,
        'price': item.price,
        'imageUrl': item.imageUrl,
      });
    }

    _orders.insert(0, order);
    notifyListeners();
  }
}