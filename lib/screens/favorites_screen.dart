import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/brand_provider.dart';
import '../models/campaign.dart';
import '../models/brand.dart';
import '../widgets/campaign_card.dart';
import '../widgets/empty_state_widget.dart';
import '../services/favorites_service.dart';
import 'campaign_detail_screen.dart';

/// Favorites Screen (Story 8.3)
/// 
/// Displays list of favorite campaigns (FR51)
/// Each favorite shows:
/// - Campaign card with full details (Story 8.3)
/// - Brand name (Story 8.3)
/// - Campaign title (Story 8.3)
/// - Discount information (Story 8.3)
/// - Expiration date (Story 8.3)
/// 
/// Empty state if no favorites: "Henüz favori kampanya yok" with CTA to browse campaigns (Story 8.3)
/// Smooth scrolling performance (Story 8.3)
/// Favorites sorted by date added (newest first) or expiration date (Story 8.3)
/// Expired campaigns shown but marked as expired (Story 8.3)
class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  List<Campaign> _favoriteCampaigns = [];
  bool _isLoading = true;
  Campaign? _removedCampaign; // For undo functionality (Story 8.4)

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadFavoriteCampaigns();
    });
  }

  /// Load favorite campaigns (Story 8.3)
  /// 
  /// List of favorite campaigns (FR51)
  /// Favorites sorted by date added (newest first) or expiration date (Story 8.3)
  Future<void> _loadFavoriteCampaigns() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final favoritesService = FavoritesService();
      final favoriteCampaigns = await favoritesService.getAllFavoriteCampaigns();
      
      // Favorites sorted by expiration date (soonest first) - Story 8.3
      favoriteCampaigns.sort((a, b) {
        // Active campaigns first, then by expiration date
        if (a.isActive && !b.isActive) return -1;
        if (!a.isActive && b.isActive) return 1;
        return a.endDate.compareTo(b.endDate);
      });

      setState(() {
        _favoriteCampaigns = favoriteCampaigns;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorilerim'),
        centerTitle: true,
      ),
      body: Consumer2<FavoritesProvider, BrandProvider>(
        builder: (context, favoritesProvider, brandProvider, child) {
          // Loading state (Story 10.2)
          // Displays loading state (FR71) - Story 10.2
          // Shows progress indicator (Story 10.2)
          // Indicates what is loading (Story 10.2)
          if (_isLoading) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    'Favoriler yükleniyor...',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                ],
              ),
            );
          }

          // Empty state if no favorites (Story 8.3, 10.3)
          // No favorites: "Henüz favori kampanya yok" with CTA to browse campaigns (FR74) - Story 10.3
          if (_favoriteCampaigns.isEmpty) {
            return EmptyStateWidget.noFavorites(
              onAction: () {
                Navigator.pop(context);
              },
            );
          }

          // List of favorite campaigns (FR51) - Story 8.3
          // Smooth scrolling performance (Story 8.3)
          return RefreshIndicator(
            onRefresh: _loadFavoriteCampaigns,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _favoriteCampaigns.length,
              itemBuilder: (context, index) {
                final campaign = _favoriteCampaigns[index];
                return _buildFavoriteCard(
                  campaign,
                  favoritesProvider,
                  brandProvider,
                  index,
                );
              },
            ),
          );
        },
      ),
    );
  }

  /// Build favorite campaign card (Story 8.3, 8.4)
  /// 
  /// Campaign card with full details (Story 8.3)
  /// Brand name (Story 8.3)
  /// Campaign title (Story 8.3)
  /// Discount information (Story 8.3)
  /// Expiration date (Story 8.3)
  /// Expired campaigns shown but marked as expired (Story 8.3)
  /// 
  /// Provides remove action (swipe to delete or remove button) (FR52) - Story 8.4
  /// Removes campaign from favorites (FR52) - Story 8.4
  Widget _buildFavoriteCard(
    Campaign campaign,
    FavoritesProvider favoritesProvider,
    BrandProvider brandProvider,
    int index,
  ) {
    // Find brand for campaign
    final brand = brandProvider.allBrands.firstWhere(
      (b) => b.id == campaign.brandId,
      orElse: () => Brand(
        id: campaign.brandId,
        name: 'Bilinmeyen Marka',
        logoUrl: '',
        category: '',
        stores: [],
      ),
    );

    // Find store for campaign
    final store = brand.stores.firstWhere(
      (s) => s.id == campaign.storeId,
      orElse: () => Store(
        id: campaign.storeId,
        brandId: campaign.brandId,
        name: 'Bilinmeyen Mağaza',
        latitude: 0.0,
        longitude: 0.0,
        address: '',
      ),
    );

    // Provides remove action (swipe to delete or remove button) (FR52) - Story 8.4
    // Use Dismissible widget for swipe-to-delete (Story 8.4)
    return Dismissible(
      key: Key('favorite_${campaign.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(
          Icons.delete,
          color: Colors.white,
          size: 32,
        ),
      ),
      onDismissed: (direction) async {
        // Removes campaign from favorites (FR52) - Story 8.4
        _removedCampaign = campaign;
        final campaignId = campaign.id;
        final scaffoldMessenger = ScaffoldMessenger.of(context);
        await favoritesProvider.toggleFavorite(campaignId);
        await _loadFavoriteCampaigns();
        
        // Shows confirmation feedback (snackbar with undo option) - Story 8.4
        // Show undo snackbar (5 second window) - Story 8.4
        if (mounted) {
          scaffoldMessenger.showSnackBar(
            SnackBar(
              content: const Text('Kampanya favorilerden çıkarıldı'),
              duration: const Duration(seconds: 5),
              action: SnackBarAction(
                label: 'Geri Al',
                textColor: Colors.white,
                onPressed: () async {
                  // Undo removal
                  if (_removedCampaign != null) {
                    await favoritesProvider.toggleFavorite(_removedCampaign!.id);
                    await _loadFavoriteCampaigns();
                    _removedCampaign = null;
                  }
                },
              ),
            ),
          );
        }
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Stack(
          children: [
            // Campaign card with full details (Story 8.3)
            CampaignCard(
              campaign: campaign,
              brand: brand,
              store: store,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CampaignDetailScreen(
                      campaign: campaign,
                      brand: brand,
                    ),
                  ),
                );
              },
            ),
            // Expired campaigns shown but marked as expired (Story 8.3)
            if (!campaign.isActive)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'SÜRESİ DOLMUŞ',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            // Remove button (alternative to swipe) - Story 8.4
            // Removal can be done from favorites screen (swipe or button) - Story 8.4
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                icon: const Icon(Icons.favorite, color: Colors.red),
                onPressed: () async {
                  // Removes campaign from favorites (FR52) - Story 8.4
                  _removedCampaign = campaign;
                  final campaignId = campaign.id;
                  final scaffoldMessenger = ScaffoldMessenger.of(context);
                  await favoritesProvider.toggleFavorite(campaignId);
                  await _loadFavoriteCampaigns();
                  
                  // Shows confirmation feedback (snackbar with undo option) - Story 8.4
                  if (mounted) {
                    scaffoldMessenger.showSnackBar(
                      SnackBar(
                        content: const Text('Kampanya favorilerden çıkarıldı'),
                        duration: const Duration(seconds: 5),
                        action: SnackBarAction(
                          label: 'Geri Al',
                          textColor: Colors.white,
                          onPressed: () async {
                            // Undo removal
                            if (_removedCampaign != null) {
                              await favoritesProvider.toggleFavorite(_removedCampaign!.id);
                              await _loadFavoriteCampaigns();
                              _removedCampaign = null;
                            }
                          },
                        ),
                      ),
                    );
                  }
                },
                tooltip: 'Favorilerden Çıkar',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

