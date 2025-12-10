import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/campaign.dart';
import '../utils/error_handler.dart';
import 'brand_service.dart';

/// Favorites Service (Story 8.1)
/// 
/// Manages favorite campaigns for users
/// Favorites persisted in SharedPreferences with key 'favorite_campaigns' (FR53)
/// Favorites persist across app sessions (FR53)
/// Favorites are stored as List of String campaign IDs (Story 8.1)
class FavoritesService {
  static final FavoritesService _instance = FavoritesService._internal();
  factory FavoritesService() => _instance;
  FavoritesService._internal();

  // Favorites persisted in SharedPreferences with key 'favorite_campaigns' (FR53) - Story 8.1
  static const String _keyFavorites = 'favorite_campaigns';

  /// Get all favorite campaign IDs (Story 8.1, 10.5)
  /// 
  /// Returns List of String campaign IDs stored in SharedPreferences
  /// Favorites persist across app sessions (FR53)
  /// Handles invalid data formats gracefully (Story 10.5)
  /// Logs errors for debugging (debugPrint) - Story 10.5
  Future<List<String>> getFavoriteCampaignIds() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final favoritesJson = prefs.getString(_keyFavorites);
      if (favoritesJson == null) return [];
      
      try {
        // Handle invalid data formats (Story 10.5)
        final List<dynamic> decoded = json.decode(favoritesJson);
        // Handle missing required fields gracefully (Story 10.5)
        return decoded.whereType<String>().toList();
      } catch (e) {
        // Handle invalid data formats (Story 10.5)
        // Log error for debugging (Story 10.5)
        ErrorHandler.logError(e, context: 'FavoritesService.getFavoriteCampaignIds - JSON parse error');
        return [];
      }
    } catch (e) {
      // Log error for debugging (Story 10.5)
      ErrorHandler.logError(e, context: 'FavoritesService.getFavoriteCampaignIds');
      return [];
    }
  }

  /// Save campaign to favorites (FR50) - Story 8.1
  /// 
  /// Methods to save campaign to favorites (FR50)
  /// Favorites persisted in SharedPreferences (FR53)
  Future<void> addFavorite(String campaignId) async {
    final favorites = await getFavoriteCampaignIds();
    if (!favorites.contains(campaignId)) {
      favorites.add(campaignId);
      await _saveFavorites(favorites);
    }
  }

  /// Remove campaign from favorites (FR52) - Story 8.1
  /// 
  /// Methods to remove campaign from favorites (FR52)
  /// Favorites persisted in SharedPreferences (FR53)
  Future<void> removeFavorite(String campaignId) async {
    final favorites = await getFavoriteCampaignIds();
    favorites.remove(campaignId);
    await _saveFavorites(favorites);
  }

  /// Get all favorite campaigns (FR51) - Story 8.1
  /// 
  /// Methods to get all favorite campaigns (FR51)
  /// Store campaign IDs, retrieve full campaign objects from BrandService (Story 8.1)
  Future<List<Campaign>> getAllFavoriteCampaigns() async {
    final favoriteIds = await getFavoriteCampaignIds();
    if (favoriteIds.isEmpty) return [];
    
    final brandService = BrandService();
    final allCampaigns = await brandService.getAllActiveCampaigns();
    
    // Filter campaigns by favorite IDs
    return allCampaigns.where((campaign) => favoriteIds.contains(campaign.id)).toList();
  }

  /// Check if campaign is favorited (Story 8.1)
  Future<bool> isFavorite(String campaignId) async {
    final favorites = await getFavoriteCampaignIds();
    return favorites.contains(campaignId);
  }

  /// Save favorites to SharedPreferences (Story 8.1, 10.5)
  /// 
  /// Favorites persisted in SharedPreferences with key 'favorite_campaigns' (FR53)
  /// Favorites persist across app sessions (FR53)
  /// Handles memory constraints gracefully (Story 10.5)
  /// Logs errors for debugging (debugPrint) - Story 10.5
  Future<void> _saveFavorites(List<String> favorites) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      // Handle memory constraints (Story 10.5) - limit favorites size
      final favoritesToSave = favorites.length > 1000 ? favorites.take(1000).toList() : favorites;
      await prefs.setString(_keyFavorites, json.encode(favoritesToSave));
    } catch (e) {
      // Log error for debugging (Story 10.5)
      ErrorHandler.logError(e, context: 'FavoritesService._saveFavorites');
      rethrow;
    }
  }

  /// Toggle favorite status (Story 8.1)
  /// 
  /// Adds campaign to favorites if not favorited, removes if already favorited
  Future<void> toggleFavorite(String campaignId) async {
    final isFav = await isFavorite(campaignId);
    if (isFav) {
      await removeFavorite(campaignId);
    } else {
      await addFavorite(campaignId);
    }
  }
}

