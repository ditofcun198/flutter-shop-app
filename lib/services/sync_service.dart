import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:doan_lttdd/database/database_helper.dart';
import 'package:doan_lttdd/services/api_service.dart';

class SyncService {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final ApiService _apiService = ApiService();
  final Connectivity _connectivity = Connectivity();

  Future<bool> isConnected() async {
    final result = await _connectivity.checkConnectivity();
    return result != ConnectivityResult.none;
  }

  Future<void> syncProducts() async {
    if (!await isConnected()) return;

    try {
      final remoteProducts = await _apiService.fetchProducts();

      for (var product in remoteProducts) {
        await _dbHelper.insert('products', {
          'id': product.id,
          'name': product.name,
          'description': product.description,
          'price': product.price,
          'discountPrice': product.discountPrice,
          'category': product.category,
          'images': product.images.join(','),
          'stock': product.stock,
          'rating': product.rating,
          'soldCount': product.soldCount,
          'brand': product.brand,
          'lastUpdated': DateTime.now().toIso8601String(),
        });
      }
    } catch (e) {
      print('Sync failed: $e');
    }
  }

  Future<void> syncCart(String userId) async {
    if (!await isConnected()) return;

    final localCart = await _dbHelper.query('cart', where: 'userId = ?', whereArgs: [userId]);
    // Send local cart items to server
    // Implementation depends on your backend API
  }

  Future<void> syncWishlist(String userId) async {
    if (!await isConnected()) return;

    final localWishlist = await _dbHelper.query('wishlist', where: 'userId = ?', whereArgs: [userId]);
    // Send local wishlist items to server
  }
}