import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/product.dart';

/// Product Service - Future Feature: Product Price Tracking
/// 
/// This service will handle:
/// - Product search and discovery
/// - Favorite product management
/// - Product price tracking at stores
/// - Price change notifications
/// 
/// Implementation planned for future Epic (TBD)
/// 
/// Usage Example (Future):
/// ```dart
/// // Add product to favorites
/// await ProductService().addFavoriteProduct('ps5-id');
/// 
/// // Check product availability at nearby stores
/// final prices = await ProductService().getProductPricesAtStores(
///   productId: 'ps5-id',
///   storeIds: ['store-1', 'store-2'],
/// );
/// 
/// // Trigger notification if product available and price matches
/// if (prices.any((p) => p.isAvailable && p.price <= targetPrice)) {
///   await NotificationService().showProductAvailableNotification(...);
/// }
/// ```
class ProductService {
  static final ProductService _instance = ProductService._internal();
  factory ProductService() => _instance;
  ProductService._internal();

  static const String _keyFavoriteProducts = 'favorite_products';

  // TODO: Future implementation
  // - Product catalog API integration
  // - Product search functionality
  // - Price tracking at stores
  // - Price change detection
  // - Integration with LocationManager for proximity-based notifications

  /// Get all favorite products for current user
  /// 
  /// Returns list of FavoriteProduct objects stored in SharedPreferences
  /// Future: Will support both guest and authenticated users
  Future<List<FavoriteProduct>> getFavoriteProducts() async {
    final prefs = await SharedPreferences.getInstance();
    final favoritesJson = prefs.getString(_keyFavoriteProducts);
    if (favoritesJson == null) return [];

    try {
      final List<dynamic> decoded = json.decode(favoritesJson);
      return decoded
          .map((item) => FavoriteProduct.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Add product to favorites
  /// 
  /// Future: Will check for duplicates, validate product exists
  Future<void> addFavoriteProduct(String productId, {double? targetPrice}) async {
    final favorites = await getFavoriteProducts();
    
    // Check if already favorited
    if (favorites.any((fav) => fav.productId == productId)) {
      return; // Already favorited
    }

    final newFavorite = FavoriteProduct(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      productId: productId,
      targetPrice: targetPrice,
    );

    favorites.add(newFavorite);
    await _saveFavoriteProducts(favorites);
  }

  /// Remove product from favorites
  Future<void> removeFavoriteProduct(String productId) async {
    final favorites = await getFavoriteProducts();
    favorites.removeWhere((fav) => fav.productId == productId);
    await _saveFavoriteProducts(favorites);
  }

  /// Check if product is favorited
  Future<bool> isFavoriteProduct(String productId) async {
    final favorites = await getFavoriteProducts();
    return favorites.any((fav) => fav.productId == productId);
  }

  /// Get product prices at specific stores
  /// 
  /// Future: Will query API for real-time prices
  /// Currently returns empty list (placeholder)
  Future<List<ProductPrice>> getProductPricesAtStores({
    required String productId,
    required List<String> storeIds,
  }) async {
    // TODO: Future implementation
    // - Query product price API
    // - Filter by storeIds
    // - Return current prices and availability
    return [];
  }

  /// Check if product is available at nearby stores
  /// 
  /// Future: Will integrate with LocationManager to check stores
  /// within geofence radius
  Future<List<ProductPrice>> checkProductAvailabilityNearby({
    required String productId,
    required double latitude,
    required double longitude,
    double radiusMeters = 1000.0, // 1km default
  }) async {
    // TODO: Future implementation
    // - Get stores within radius using LocationService
    // - Query product prices for those stores
    // - Filter by availability
    return [];
  }

  /// Update last notification time for favorite product
  /// 
  /// Prevents notification spam by tracking when user was last notified
  Future<void> updateLastNotifiedAt(String productId) async {
    final favorites = await getFavoriteProducts();
    final favorite = favorites.firstWhere(
      (fav) => fav.productId == productId,
      orElse: () => throw Exception('Favorite product not found'),
    );

    final updatedFavorite = FavoriteProduct(
      id: favorite.id,
      userId: favorite.userId,
      productId: favorite.productId,
      targetPrice: favorite.targetPrice,
      createdAt: favorite.createdAt,
      lastNotifiedAt: DateTime.now(),
    );

    favorites.removeWhere((fav) => fav.productId == productId);
    favorites.add(updatedFavorite);
    await _saveFavoriteProducts(favorites);
  }

  /// Save favorite products to SharedPreferences
  Future<void> _saveFavoriteProducts(List<FavoriteProduct> favorites) async {
    final prefs = await SharedPreferences.getInstance();
    final favoritesJson = json.encode(
      favorites.map((fav) => fav.toJson()).toList(),
    );
    await prefs.setString(_keyFavoriteProducts, favoritesJson);
  }
}

