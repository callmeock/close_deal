/// Product Model - Future Feature: Product Price Tracking
/// 
/// This model will be used for tracking favorite products (e.g., PS5)
/// Users can add products to their favorites and receive notifications
/// when the product is available at nearby stores with price information.
/// 
/// Implementation planned for future Epic (TBD)
class Product {
  final String id;
  final String name;
  final String? description;
  final String? imageUrl;
  final String? category;
  final String? brandId; // Optional: if product is brand-specific
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Product({
    required this.id,
    required this.name,
    this.description,
    this.imageUrl,
    this.category,
    this.brandId,
    this.createdAt,
    this.updatedAt,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      imageUrl: json['imageUrl'] as String?,
      category: json['category'] as String?,
      brandId: json['brandId'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'imageUrl': imageUrl,
      'category': category,
      'brandId': brandId,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }
}

/// Product Price Model - Future Feature
/// 
/// Tracks product prices at specific stores
/// Used for price comparison and notification triggers
class ProductPrice {
  final String id;
  final String productId;
  final String storeId;
  final double price;
  final String? currency; // Default: 'TRY' for Turkish Lira
  final DateTime? validUntil; // Price validity period
  final bool isAvailable; // Product availability at store
  final DateTime? lastUpdated;

  ProductPrice({
    required this.id,
    required this.productId,
    required this.storeId,
    required this.price,
    this.currency = 'TRY',
    this.validUntil,
    this.isAvailable = true,
    this.lastUpdated,
  });

  factory ProductPrice.fromJson(Map<String, dynamic> json) {
    return ProductPrice(
      id: json['id'] as String,
      productId: json['productId'] as String,
      storeId: json['storeId'] as String,
      price: (json['price'] as num).toDouble(),
      currency: json['currency'] as String? ?? 'TRY',
      validUntil: json['validUntil'] != null
          ? DateTime.parse(json['validUntil'] as String)
          : null,
      isAvailable: json['isAvailable'] as bool? ?? true,
      lastUpdated: json['lastUpdated'] != null
          ? DateTime.parse(json['lastUpdated'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'productId': productId,
      'storeId': storeId,
      'price': price,
      'currency': currency,
      'validUntil': validUntil?.toIso8601String(),
      'isAvailable': isAvailable,
      'lastUpdated': lastUpdated?.toIso8601String(),
    };
  }
}

/// User Favorite Product Model - Future Feature
/// 
/// Tracks which products users have added to their favorites
/// Used for notification triggers when user is near a store
/// with the favorite product available
class FavoriteProduct {
  final String id;
  final String userId; // Optional: for authenticated users
  final String productId;
  final double? targetPrice; // Optional: notify if price drops below this
  final DateTime createdAt;
  final DateTime? lastNotifiedAt; // Prevent notification spam

  FavoriteProduct({
    required this.id,
    this.userId = '', // Empty for guest users
    required this.productId,
    this.targetPrice,
    DateTime? createdAt,
    this.lastNotifiedAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory FavoriteProduct.fromJson(Map<String, dynamic> json) {
    return FavoriteProduct(
      id: json['id'] as String,
      userId: json['userId'] as String? ?? '',
      productId: json['productId'] as String,
      targetPrice: json['targetPrice'] != null
          ? (json['targetPrice'] as num).toDouble()
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      lastNotifiedAt: json['lastNotifiedAt'] != null
          ? DateTime.parse(json['lastNotifiedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'productId': productId,
      'targetPrice': targetPrice,
      'createdAt': createdAt.toIso8601String(),
      'lastNotifiedAt': lastNotifiedAt?.toIso8601String(),
    };
  }
}

