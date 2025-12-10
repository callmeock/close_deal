import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/brand_provider.dart';
import '../models/brand.dart';
import '../services/location_manager.dart';
import '../widgets/campaign_card.dart';
import '../widgets/empty_state_widget.dart';
import 'campaign_detail_screen.dart';
import 'brand_selection_screen.dart';
import 'profile_screen.dart';
import 'map_screen.dart';
import 'favorites_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    // Listen to app lifecycle changes (Story 5.5)
    WidgetsBinding.instance.addObserver(this);
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<BrandProvider>();
      provider.loadBrands().then((_) {
        // Load campaigns for selected brands (Story 5.2)
        // Campaign expiration checked on initial load (Story 5.5)
        provider.loadCampaignsForSelectedBrands();
      });
      // Konum izlemeyi başlat
      LocationManager().refreshMonitoring();
    });
  }

  @override
  void dispose() {
    // Remove lifecycle observer (Story 5.5)
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    
    // Campaign expiration checked on app resume (Story 5.5)
    if (state == AppLifecycleState.resumed) {
      final provider = context.read<BrandProvider>();
      provider.onAppResume();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Close Deal',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const FavoritesScreen(),
                ),
              );
            },
            tooltip: 'Favoriler',
          ),
          IconButton(
            icon: const Icon(Icons.map),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const MapScreen(),
                ),
              );
            },
            tooltip: 'Harita',
          ),
          IconButton(
            icon: const Icon(Icons.tune),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const BrandSelectionScreen(),
                ),
              );
            },
            tooltip: 'Marka Seç',
          ),
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ProfileScreen(),
                ),
              );
            },
            tooltip: 'Profil',
          ),
        ],
      ),
      body: Consumer<BrandProvider>(
        builder: (context, provider, child) {
          // Loading state (Story 10.2)
          // Displays loading state (FR71) - Story 10.2
          // Shows progress indicator (Story 10.2)
          // Indicates what is loading (Story 10.2)
          if (provider.isLoading) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    'Yükleniyor...',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                ],
              ),
            );
          }

          // Error state (Story 10.1)
          // Displays user-friendly error message (FR70) - Story 10.1
          // Shows retry button/mechanism (FR73) - Story 10.1
          if (provider.error != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Bir hata oluştu',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Theme.of(context).colorScheme.error,
                          ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      provider.error!,
                      style: Theme.of(context).textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    // Retry mechanism (FR73) - Story 10.1
                    // Allows user to retry failed operation (FR73) - Story 10.1
                    ElevatedButton.icon(
                      onPressed: provider.isLoading
                          ? null
                          : () {
                              provider.loadBrands();
                              provider.loadCampaignsForSelectedBrands();
                            },
                      icon: provider.isLoading
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.refresh),
                      label: Text(provider.isLoading ? 'Yükleniyor...' : 'Tekrar Dene'),
                    ),
                  ],
                ),
              ),
            );
          }

          // Empty state if no brands selected (Story 3.5, 10.3)
          // No selected brands: "Henüz marka seçmediniz" with CTA to select brands (FR35, FR74) - Story 10.3
          if (provider.selectedBrands.isEmpty) {
            return EmptyStateWidget.noSelectedBrands(
              onAction: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const BrandSelectionScreen(),
                  ),
                );
              },
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              await provider.loadBrands();
              // Reload campaigns for selected brands (Story 5.2)
              await provider.loadCampaignsForSelectedBrands();
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildSelectedBrandsSection(provider),
                const SizedBox(height: 24),
                _buildCampaignsSection(provider),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Build selected brands section (Story 3.5)
  /// 
  /// - Horizontal scrollable list of selected brands (FR14)
  /// - Each brand chip shows: logo/icon, name, selected state indicator
  /// - "Marka Seç" entry point (FR15)
  Widget _buildSelectedBrandsSection(BrandProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Seçili Markalar',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            // "Marka Seç" entry point (FR15) - Story 3.5
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const BrandSelectionScreen(),
                  ),
                );
              },
              child: const Text('Düzenle'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Horizontal scrollable list (FR14) - Story 3.5
        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: provider.selectedBrands.length,
            itemBuilder: (context, index) {
              final brand = provider.selectedBrands[index];
              return _buildBrandChip(brand);
            },
          ),
        ),
      ],
    );
  }

  /// Build brand chip with logo, name, and selected indicator (Story 3.5)
  Widget _buildBrandChip(Brand brand) {
    return Container(
      width: 120,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
          width: 1.5,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Brand logo/icon (small) - Story 3.5
          Stack(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: brand.logoUrl.isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          brand.logoUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Icon(
                              Icons.store,
                              size: 24,
                              color: Theme.of(context).colorScheme.primary,
                            );
                          },
                        ),
                      )
                    : Icon(
                        Icons.store,
                        size: 24,
                        color: Theme.of(context).colorScheme.primary,
                      ),
              ),
              // Selected state indicator (Story 3.5)
              Positioned(
                right: 0,
                top: 0,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Theme.of(context).colorScheme.surface,
                      width: 2,
                    ),
                  ),
                  child: const Icon(
                    Icons.check,
                    size: 10,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Brand name - Story 3.5
          Text(
            brand.name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  /// Build campaigns section (Story 5.2)
  /// 
  /// - List of active campaigns for selected brands (FR26)
  /// - Campaigns filtered to show only those for selected brands (FR27)
  /// - Loading state while campaigns load
  /// - Empty state: "Yakınında kampanya yok" if no campaigns (FR34)
  /// - Expired campaigns are automatically filtered out (FR31)
  Widget _buildCampaignsSection(BrandProvider provider) {
    // Loading state while campaigns load (Story 5.2, 10.2)
    // Displays loading state (FR71) - Story 10.2
    // Shows progress indicator (Story 10.2)
    // Indicates what is loading (Story 10.2)
    if (provider.isLoading) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(
                'Kampanyalar yükleniyor...',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
              ),
            ],
          ),
        ),
      );
    }

    // Empty state: "Yakınında kampanya yok" if no campaigns (FR34, FR74) - Story 5.2, 10.3
    // No campaigns: "Yakınında kampanya yok" with suggestion to check later (FR34, FR74) - Story 10.3
    if (provider.nearbyCampaigns.isEmpty) {
      return EmptyStateWidget.noCampaigns();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Yakındaki Kampanyalar',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        // Use ListView.builder for performance (Story 5.2)
        // List renders within 500ms for 50 campaigns (NFR)
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: provider.nearbyCampaigns.length,
          itemBuilder: (context, index) {
            final campaign = provider.nearbyCampaigns[index];
            
            // Find brand for this campaign (handle gracefully if not found)
            Brand? brand;
            try {
              brand = provider.selectedBrands.firstWhere(
                (b) => b.id == campaign.brandId || b.id == campaign.brandId.toString(),
              );
            } catch (e) {
              try {
                brand = provider.allBrands.firstWhere(
                  (b) => b.id == campaign.brandId || b.id == campaign.brandId.toString(),
                );
              } catch (e) {
                debugPrint('Brand bulunamadı: ${campaign.brandId}');
                return const SizedBox.shrink(); // Skip this campaign if brand not found
              }
            }
            
            // Find store for this campaign (handle gracefully if not found)
            Store? store;
            final storeIdStr = campaign.storeId.toString();
            
            // Check if this is an all-stores campaign (storeId is '*' or empty)
            if (storeIdStr == '*' || storeIdStr.isEmpty) {
              // For all-stores campaigns, use the first store (or nearest if location available)
              if (brand.stores.isNotEmpty) {
                store = brand.stores.first;
                debugPrint('Tüm mağazalar kampanyası için ilk mağaza kullanılıyor: ${store.name}');
              } else {
                debugPrint('Markanın mağazası yok: ${brand.id}');
                return const SizedBox.shrink();
              }
            } else {
              // For specific store campaigns, find the exact store
              try {
                store = brand.stores.firstWhere(
                  (s) => s.id == storeIdStr || s.id.toString() == storeIdStr,
                );
              } catch (e) {
                if (brand.stores.isNotEmpty) {
                  store = brand.stores.first; // Use first store as fallback
                  debugPrint('Store bulunamadı ($storeIdStr), ilk mağaza kullanılıyor: ${store.name}');
                } else {
                  debugPrint('Store bulunamadı: $storeIdStr for brand ${brand.id}');
                  return const SizedBox.shrink(); // Skip this campaign if store not found
                }
              }
            }
            
            if (brand == null || store == null) {
              return const SizedBox.shrink(); // Skip if brand or store is null
            }
            // Use reusable CampaignCard widget (Story 5.3)
            return CampaignCard(
              campaign: campaign,
              brand: brand!,
              store: store!,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CampaignDetailScreen(
                      campaign: campaign,
                      brand: brand!,
                    ),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }

}

