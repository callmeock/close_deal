import 'package:flutter/foundation.dart';
import '../models/campaign.dart';
import '../services/favorites_service.dart';
import '../utils/error_handler.dart';

class FavoritesProvider with ChangeNotifier {
  final FavoritesService _favoritesService = FavoritesService();
  final Set<String> _favoriteIds = {};
  bool _isLoading = false;

  Set<String> get favoriteIds => _favoriteIds;
  bool get isLoading => _isLoading;

  /// Load favorites (Story 10.2, 10.5)
  /// 
  /// Displays loading state (FR71) - Story 10.2
  /// Prevents duplicate requests while loading (Story 10.2)
  /// Handles concurrent operations gracefully (Story 10.5)
  /// Logs errors for debugging (debugPrint) - Story 10.5
  Future<void> loadFavorites() async {
    // Prevents duplicate requests while loading (Story 10.2, 10.5)
    // Handles concurrent operations gracefully (Story 10.5)
    if (_isLoading) return;
    
    _isLoading = true;
    notifyListeners();

    try {
      final ids = await _favoritesService.getFavoriteCampaignIds();
      _favoriteIds.clear();
      _favoriteIds.addAll(ids);
    } catch (e, stackTrace) {
      // Logs errors for debugging (debugPrint) - Story 10.5
      debugPrint('Favoriler yüklenemedi: $e');
      ErrorHandler.logError(e, context: 'FavoritesProvider.loadFavorites', stackTrace: stackTrace);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggleFavorite(String campaignId) async {
    await _favoritesService.toggleFavorite(campaignId);
    await loadFavorites();
  }

  bool isFavorite(String campaignId) {
    return _favoriteIds.contains(campaignId);
  }

  Future<List<Campaign>> getFavoriteCampaigns(
      List<Campaign> allCampaigns) async {
    await loadFavorites();
    return allCampaigns
        .where((campaign) => _favoriteIds.contains(campaign.id))
        .toList();
  }
}

