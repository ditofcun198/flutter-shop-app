import 'package:flutter/material.dart';
import 'package:doan_lttdd/models/cart_item_model.dart';
import 'package:doan_lttdd/database/database_helper.dart';

class CartProvider with ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  List<CartItem> _items = [];
  bool _isLoading = false;
  String? _errorMessage;
  String? _userId;

  List<CartItem> get items => _items;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  double get totalPrice => _items.fold(0, (sum, item) => sum + item.totalPrice);

  Future<void> loadCart(String userId) async {
    _userId = userId;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final cartData = await _dbHelper.getCartItems(userId);
      _items = cartData.map((data) => CartItem.fromMap(data)).toList();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addToCart(
      String userId,
      String productId,
      String name,
      String imageUrl,
      double price,
      ) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      await _dbHelper.addToCart(
        userId,
        productId,
        name,
        imageUrl,
        price,
      );

      await loadCart(userId);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> increaseQuantity(String productId) async {
    if (_userId == null) return;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _dbHelper.increaseQuantity(_userId!, productId);
      await loadCart(_userId!);
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> decreaseQuantity(String productId) async {
    if (_userId == null) return;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _dbHelper.decreaseQuantity(_userId!, productId);
      await loadCart(_userId!);
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> removeFromCart(String productId) async {
    if (_userId == null) return;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _dbHelper.removeFromCart(_userId!, productId);
      await loadCart(_userId!);
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> clearCart() async {
    if (_userId == null) return;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _dbHelper.clearCart(_userId!);
      _items.clear();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshTotal() async {
    // Total được tính từ items, không cần refresh riêng
    notifyListeners();
  }

  Future<String?> checkout({
    required String fullName,
    required String phone,
    required String address,
    String paymentMethod = 'COD',
  }) async {
    if (_userId == null) return null;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final orderId = await _dbHelper.checkoutCart(
        userId: _userId!,
        fullName: fullName,
        phone: phone,
        address: address,
        paymentMethod: paymentMethod,
      );
      _items.clear();
      return orderId;
    } catch (e) {
      _errorMessage = e.toString();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}