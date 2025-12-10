import 'package:flutter/foundation.dart';

class Campaign {
  final String id;
  final String brandId;
  final String storeId;
  final String title;
  final String description;
  final double? discountPercentage;
  final String? discountCode;
  final DateTime startDate;
  final DateTime endDate;
  final String? imageUrl;
  final bool isExclusive; // Uygulamaya özel indirim mi?
  final List<String>? cities; // Kampanyanın geçerli olduğu şehirler (virgülle ayrılmış, boşsa tüm şehirler)

  Campaign({
    required this.id,
    required this.brandId,
    required this.storeId,
    required this.title,
    required this.description,
    this.discountPercentage,
    this.discountCode,
    required this.startDate,
    required this.endDate,
    this.imageUrl,
    this.isExclusive = false,
    this.cities,
  });

  factory Campaign.fromJson(Map<String, dynamic> json) {
    // Handle invalid data formats (Story 10.5)
    // Handles missing required fields gracefully (Story 10.5)
    try {
      // Validate required fields (Story 10.5)
      if (json['id'] == null || json['brandId'] == null || 
          json['storeId'] == null || json['title'] == null ||
          json['description'] == null || json['startDate'] == null ||
          json['endDate'] == null) {
        throw FormatException('Missing required fields in Campaign JSON');
      }

      // Parse cities list (comma-separated string)
      List<String>? cities;
      if (json['cities'] != null) {
        if (json['cities'] is String) {
          final citiesStr = json['cities'] as String;
          cities = citiesStr.split(',').map((c) => c.trim()).where((c) => c.isNotEmpty).toList();
          if (cities.isEmpty) cities = null;
        } else if (json['cities'] is List) {
          cities = (json['cities'] as List).map((c) => c.toString().trim()).where((c) => c.isNotEmpty).toList();
          if (cities.isEmpty) cities = null;
        }
      }

      return Campaign(
        id: json['id'] as String,
        brandId: json['brandId'] as String,
        storeId: json['storeId'] as String,
        title: json['title'] as String,
        description: json['description'] as String,
        discountPercentage: json['discountPercentage'] != null
            ? (json['discountPercentage'] as num).toDouble()
            : null,
        discountCode: json['discountCode'] as String?,
        startDate: DateTime.parse(json['startDate'] as String),
        endDate: DateTime.parse(json['endDate'] as String),
        imageUrl: json['imageUrl'] as String?,
        isExclusive: json['isExclusive'] as bool? ?? false,
        cities: cities,
      );
    } catch (e) {
      // Log error for debugging (Story 10.5)
      debugPrint('Error parsing Campaign: $e');
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'brandId': brandId,
      'storeId': storeId,
      'title': title,
      'description': description,
      'discountPercentage': discountPercentage,
      'discountCode': discountCode,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'imageUrl': imageUrl,
      'isExclusive': isExclusive,
      'cities': cities?.join(', '),
    };
  }

  bool get isActive {
    final now = DateTime.now();
    return now.isAfter(startDate) && now.isBefore(endDate);
  }
}

