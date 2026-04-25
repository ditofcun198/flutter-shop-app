import 'package:flutter/material.dart';
import 'package:doan_lttdd/models/product_model.dart';
import 'package:doan_lttdd/services/api_service.dart';
import 'package:doan_lttdd/services/sync_service.dart';
import 'package:doan_lttdd/database/database_helper.dart';

class ProductProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  final SyncService _syncService = SyncService();
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  List<Product> _products = [];
  List<Product> _recommendedProducts = [];
  String _selectedCategory = 'All';
  bool _isLoading = false;
  String? _error;

  List<Product> get products => _products;
  List<Product> get recommendedProducts => _recommendedProducts;
  String get selectedCategory => _selectedCategory;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadProducts() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Load from local database first
      final localProducts = await _dbHelper.query('products');
      if (localProducts.isNotEmpty) {
        _products = localProducts.map((p) => Product.fromJson(p)).toList();
        notifyListeners();
      }

      // Sync with server
      await _syncService.syncProducts();

      // Reload from database after sync
      final updatedProducts = await _dbHelper.query('products');
      _products = updatedProducts.map((p) => Product.fromJson(p)).toList();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadRecommendedProducts(String userId) async {
    try {
      final recommendations = await _apiService.getRecommendedProducts(userId);
      _recommendedProducts = recommendations;
      notifyListeners();
    } catch (e) {
      print('Failed to load recommendations: $e');
    }
  }

  void filterByCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  List<Product> get filteredProducts {
    if (_selectedCategory == 'All') {
      return _products;
    }
    return _products.where((p) => p.category == _selectedCategory).toList();
  }

  Product? getProductById(String id) {
    try {
      return _products.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }
}