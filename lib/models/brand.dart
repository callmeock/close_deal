import 'package:flutter/foundation.dart';

class Brand {
  final String id;
  final String name;
  final String logoUrl;
  final String category;
  final List<Store> stores;

  Brand({
    required this.id,
    required this.name,
    required this.logoUrl,
    required this.category,
    required this.stores,
  });

  factory Brand.fromJson(Map<String, dynamic> json) {
    // Handle invalid data formats (Story 10.5)
    // Handles missing required fields gracefully (Story 10.5)
    try {
      return Brand(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        logoUrl: json['logoUrl'] as String? ?? '',
        category: json['category'] as String? ?? 'Genel',
        stores: (json['stores'] as List<dynamic>?)
                ?.map((store) {
                  try {
                    return Store.fromJson(store as Map<String, dynamic>);
                  } catch (e) {
                    // Log error for debugging (Story 10.5)
                    debugPrint('Error parsing store: $e');
                    return null;
                  }
                })
                .whereType<Store>()
                .toList() ??
            [],
      );
    } catch (e) {
      // Log error for debugging (Story 10.5)
      debugPrint('Error parsing Brand: $e');
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'logoUrl': logoUrl,
      'category': category,
      'stores': stores.map((store) => store.toJson()).toList(),
    };
  }
}

class Store {
  final String id;
  final String brandId;
  final String name;
  final double latitude;
  final double longitude;
  final String address;
  final double radius; // Metre cinsinden bildirim yarıçapı
  final String? city; // Şehir bilgisi (opsiyonel)

  Store({
    required this.id,
    required this.brandId,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.address,
    this.radius = 100.0, // Varsayılan 100 metre
    this.city,
  });

  factory Store.fromJson(Map<String, dynamic> json) {
    // Handle invalid data formats (Story 10.5)
    // Handles missing required fields gracefully (Story 10.5)
    try {
      return Store(
        id: json['id'] as String? ?? '',
        brandId: json['brandId'] as String? ?? '',
        name: json['name'] as String? ?? '',
        latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
        longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
        address: json['address'] as String? ?? '',
        radius: (json['radius'] as num?)?.toDouble() ?? 100.0,
        city: json['city'] as String?,
      );
    } catch (e) {
      // Log error for debugging (Story 10.5)
      debugPrint('Error parsing Store: $e');
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'brandId': brandId,
      'name': name,
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'radius': radius,
      'city': city,
    };
  }
}

