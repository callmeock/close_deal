import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/campaign.dart';
import '../models/brand.dart';
import '../providers/favorites_provider.dart';
import '../services/location_service.dart';
import 'map_screen.dart';

/// Campaign Detail Screen (Story 5.4)
/// 
/// Displays detailed campaign information including:
/// - Full campaign title (FR33)
/// - Brand name and logo
/// - Complete description (FR33)
/// - Discount percentage and code (FR33)
/// - Campaign expiration date and time (FR33)
/// - Store information (name, address, distance) (FR33)
/// - Map option to view store location (FR33)
/// - "Favorilere Ekle" (Add to Favorites) button
/// - Exclusive badge if applicable (FR29)
class CampaignDetailScreen extends StatelessWidget {
  final Campaign campaign;
  final Brand brand;

  const CampaignDetailScreen({
    super.key,
    required this.campaign,
    required this.brand,
  });

  @override
  Widget build(BuildContext context) {
    // Find store for this campaign (Story 5.4)
    final store = brand.stores.firstWhere(
      (s) => s.id == campaign.storeId,
      orElse: () => brand.stores.first,
    );
    
    return Consumer<FavoritesProvider>(
      builder: (context, favoritesProvider, child) {
        final isFavorite = favoritesProvider.isFavorite(campaign.id);
        
        return Scaffold(
          appBar: AppBar(
            // Brand name and logo (Story 5.4)
            leading: brand.logoUrl.isNotEmpty
                ? Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        brand.logoUrl,
                        errorBuilder: (context, error, stackTrace) {
                          return Icon(
                            Icons.store,
                            color: Theme.of(context).colorScheme.onPrimary,
                          );
                        },
                      ),
                    ),
                  )
                : null,
            title: Text(brand.name),
            actions: [
              // "Favorilere Ekle" (Add to Favorites) button (Story 5.4, 8.2)
              // Saves campaign to favorites (FR50) - Story 8.2
              // Updates favorite button state (shows "Favorilerden Çıkar" if already favorited) - Story 8.2
              IconButton(
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? Colors.red : null,
                ),
                onPressed: () async {
                  // Saves campaign to favorites (FR50) - Story 8.2
                  // Removes campaign from favorites (FR52) - Story 8.4
                  // Removal can be done from campaign detail screen (if favorited) - Story 8.4
                  final wasFavorite = isFavorite;
                  await favoritesProvider.toggleFavorite(campaign.id);
                  
                  // Shows confirmation feedback (snackbar) - Story 8.2, 8.4
                  // Shows confirmation feedback (snackbar with undo option) - Story 8.4
                  if (context.mounted) {
                    final newIsFavorite = favoritesProvider.isFavorite(campaign.id);
                    final message = newIsFavorite 
                        ? 'Kampanya favorilere eklendi'
                        : 'Kampanya favorilerden çıkarıldı';
                    
                    // Show undo snackbar for removal (Story 8.4)
                    if (!newIsFavorite && wasFavorite) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(message),
                          duration: const Duration(seconds: 5),
                          action: SnackBarAction(
                            label: 'Geri Al',
                            textColor: Colors.white,
                            onPressed: () async {
                              // Undo removal
                              await favoritesProvider.toggleFavorite(campaign.id);
                            },
                          ),
                        ),
                      );
                    } else {
                      // Regular snackbar for add (Story 8.2)
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(message),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    }
                  }
                },
                tooltip: isFavorite ? 'Favorilerden Çıkar' : 'Favorilere Ekle',
              ),
            ],
          ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Campaign image or placeholder (Story 5.4)
            Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: campaign.imageUrl == null || campaign.imageUrl!.isEmpty
                    ? LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Theme.of(context).colorScheme.primary,
                          Theme.of(context).colorScheme.secondary,
                        ],
                      )
                    : null,
              ),
              child: campaign.imageUrl != null && campaign.imageUrl!.isNotEmpty
                  ? Image.network(
                      campaign.imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return _buildImagePlaceholder(context);
                      },
                    )
                  : _buildImagePlaceholder(context),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Exclusive badge if applicable (FR29) - Story 5.4
                  if (campaign.isExclusive)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.orange.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.orange),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.star, size: 16, color: Colors.orange),
                          SizedBox(width: 4),
                          Text(
                            'ÖZEL',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.orange,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 16),
                  // Full campaign title (FR33) - Story 5.4
                  Text(
                    campaign.title,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  // Complete description (FR33) - Story 5.4
                  Text(
                    campaign.description,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.grey[700],
                        ),
                  ),
                  const SizedBox(height: 24),
                  if (campaign.discountCode != null) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Theme.of(context).colorScheme.primary,
                          width: 2,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.tag,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'İndirim Kodu',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  campaign.discountCode!,
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 2,
                                    color: Theme.of(context).colorScheme.primary,
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.copy),
                                onPressed: () {
                                  Clipboard.setData(
                                    ClipboardData(text: campaign.discountCode!),
                                  );
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Kod panoya kopyalandı!'),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                  // Campaign expiration date and time (FR33) - Story 5.4
                  _buildInfoCard(
                    context,
                    Icons.access_time,
                    'Geçerlilik Süresi',
                    _formatExpirationDate(campaign.startDate, campaign.endDate),
                  ),
                  const SizedBox(height: 12),
                  // Store information (name, address, distance) (FR33) - Story 5.4
                  _buildStoreInfoCard(context, store),
                ],
              ),
            ),
          ],
        ),
      ),
      // Map option to view store location (FR33) - Story 5.4
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton.icon(
            onPressed: () {
              // Navigate to map with store location (Story 5.4)
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => MapScreen(
                    initialStore: store,
                    initialBrand: brand,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.map),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            label: const Text(
              'Mağazaya Git',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
        );
      },
    );
  }

  /// Build image placeholder (Story 5.4)
  Widget _buildImagePlaceholder(BuildContext context) {
    return Stack(
      children: [
        Center(
          child: Icon(
            campaign.isExclusive ? Icons.star : Icons.local_offer,
            size: 80,
            color: Colors.white.withValues(alpha: 0.3),
          ),
        ),
        if (campaign.discountPercentage != null)
          Positioned(
            top: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25),
              ),
              child: Text(
                '%${campaign.discountPercentage!.toInt()} İNDİRİM',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// Build store info card with address and distance (Story 5.4)
  Widget _buildStoreInfoCard(BuildContext context, Store store) {
    final locationService = LocationService();
    final currentPosition = locationService.currentPosition;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.store,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mağaza',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      store.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Store address (Story 5.4)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.location_on,
                size: 16,
                color: Colors.grey[600],
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  store.address,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[700],
                  ),
                ),
              ),
            ],
          ),
          // Distance to store (if location available) (Story 5.4)
          if (currentPosition != null) ...[
            const SizedBox(height: 8),
            FutureBuilder<double>(
              future: Future.value(
                locationService.calculateDistance(
                  currentPosition.latitude,
                  currentPosition.longitude,
                  store.latitude,
                  store.longitude,
                ),
              ),
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  final distance = snapshot.data!;
                  return Row(
                    children: [
                      Icon(
                        Icons.straighten,
                        size: 16,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${distance.toStringAsFixed(0)} m uzaklıkta',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[700],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoCard(
    BuildContext context,
    IconData icon,
    String title,
    String value,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Format expiration date/time (FR33) - Story 5.4
  /// 
  /// Uses intl package for date formatting
  String _formatExpirationDate(DateTime startDate, DateTime endDate) {
    final now = DateTime.now();
    final startFormatted = DateFormat('dd/MM/yyyy').format(startDate);
    final endFormatted = DateFormat('dd/MM/yyyy HH:mm').format(endDate);
    final difference = endDate.difference(now);

    if (difference.inDays > 0) {
      return '$startFormatted - $endFormatted\n(${difference.inDays} gün kaldı)';
    } else if (difference.inHours > 0) {
      return '$startFormatted - $endFormatted\n(${difference.inHours} saat kaldı)';
    } else if (difference.inMinutes > 0) {
      return '$startFormatted - $endFormatted\n(${difference.inMinutes} dakika kaldı)';
    } else {
      return '$startFormatted - $endFormatted\n(Süresi doldu)';
    }
  }
}

