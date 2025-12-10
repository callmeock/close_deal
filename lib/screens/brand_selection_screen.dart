import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/brand_provider.dart';
import '../models/brand.dart';
import '../services/location_manager.dart';
import '../widgets/empty_state_widget.dart';
import 'profile_creation_screen.dart';

class BrandSelectionScreen extends StatefulWidget {
  final bool isOnboarding;
  
  const BrandSelectionScreen({
    super.key,
    this.isOnboarding = false,
  });

  @override
  State<BrandSelectionScreen> createState() => _BrandSelectionScreenState();
}

class _BrandSelectionScreenState extends State<BrandSelectionScreen> {
  String? _selectedCategory;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BrandProvider>().loadBrands();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Marka Seç'),
        actions: [
          Consumer<BrandProvider>(
            builder: (context, provider, child) {
              final selectedCount = provider.selectedBrands.length;
              if (selectedCount > 0) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 12.0),
                  child: Chip(
                    label: Text(
                      '$selectedCount seçili',
                      style: const TextStyle(fontSize: 12),
                    ),
                    backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: Consumer<BrandProvider>(
        builder: (context, provider, child) {
          // Loading state (Story 3.2, 10.2)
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
                    'Markalar yükleniyor...',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                ],
              ),
            );
          }

          // Error state (Story 3.2, 10.1)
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
                      'Markalar yüklenirken bir hata oluştu',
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

          final brands = _filterBrands(provider.allBrands);
          final categories = provider.allBrands
              .map((b) => b.category)
              .toSet()
              .toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Search field (FR7) - Story 3.3
                    TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Marka ara...',
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Theme.of(context).colorScheme.surface,
                      ),
                      // Instant search results as user types (Story 3.3)
                      // Updates instantly (<100ms response time)
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 12),
                    // Category filter chips (FR8) - Story 3.3
                    SizedBox(
                      height: 40,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: categories.length + 1, // +1 for "Tümü" chip
                        itemBuilder: (context, index) {
                          // "Tümü" (All) chip as first item (Story 3.3)
                          if (index == 0) {
                            final isAllSelected = _selectedCategory == null;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: FilterChip(
                                label: const Text('Tümü'),
                                selected: isAllSelected,
                                onSelected: (selected) {
                                  setState(() {
                                    _selectedCategory = null; // Show all brands
                                  });
                                },
                              ),
                            );
                          }
                          
                          // Category chips
                          final category = categories[index - 1];
                          final isSelected = _selectedCategory == category;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              label: Text(category),
                              selected: isSelected, // Active filter indication (Story 3.3)
                              onSelected: (selected) {
                                setState(() {
                                  _selectedCategory = selected ? category : null;
                                });
                              },
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: brands.isEmpty
                    ? EmptyStateWidget.noBrands(
                        message: 'Aradığınız kriterlere uygun marka bulunamadı.\nLütfen farklı bir arama yapmayı deneyin.',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: brands.length,
                        itemBuilder: (context, index) {
                          final brand = brands[index];
                          final isSelected = provider.isBrandSelected(brand.id);
                          return _buildBrandCard(brand, isSelected, provider);
                        },
                      ),
              ),
              // Onboarding flow: Show "Continue" button
              if (widget.isOnboarding)
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        // Navigate to profile creation screen (Story 2.6)
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (context) => const ProfileCreationScreen(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text(
                        'Devam Et',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Filter brands by search query and category (Story 3.3)
  /// 
  /// - Search is case-insensitive (FR7)
  /// - Filters brands by name or category
  /// - Category filter persists while on screen (FR8)
  List<Brand> _filterBrands(List<Brand> brands) {
    var filtered = brands;

    // Category filter (FR8) - Story 3.3
    // Filter state persists while on screen
    if (_selectedCategory != null) {
      filtered = filtered
          .where((brand) => brand.category == _selectedCategory)
          .toList();
    }

    // Search filter (FR7) - Story 3.3
    // Case-insensitive search, instant results (<100ms)
    final query = _searchController.text.toLowerCase().trim();
    if (query.isNotEmpty) {
      filtered = filtered
          .where((brand) =>
              brand.name.toLowerCase().contains(query) ||
              brand.category.toLowerCase().contains(query))
          .toList();
    }

    return filtered;
  }

  /// Build brand card with selection state (Story 3.4)
  /// 
  /// Visual indication:
  /// - Selected: Colored border (primary color #7B1FA2), highlighted background, checkmark icon (FR11)
  /// - Unselected: Gray background, no border
  Widget _buildBrandCard(Brand brand, bool isSelected, BrandProvider provider) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: isSelected ? 4 : 1,
      // Selected: Colored border (primary color #7B1FA2) - Story 3.4
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isSelected
            ? BorderSide(
                color: Theme.of(context).colorScheme.primary, // #7B1FA2
                width: 2,
              )
            : BorderSide.none,
      ),
      // Highlighted background for selected state (Story 3.4)
      color: isSelected
          ? Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.1)
          : Theme.of(context).colorScheme.surface,
      child: InkWell(
        onTap: () {
          provider.toggleBrandSelection(brand.id);
          // Marka seçimi değiştiğinde konum izlemeyi yenile
          LocationManager().refreshMonitoring();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Row(
            children: [
        // Brand logo/icon (Story 3.2)
              _buildBrandLogo(brand),
              const SizedBox(width: 16),
              // Brand name and category - linear layout
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
        // Brand name (Story 3.2)
                    Text(
          brand.name,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        fontSize: 16,
          ),
        ),
                    // Category label (Story 3.2) - inline with brand name
                    if (brand.category.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Chip(
                label: Text(
                  brand.category,
                            style: const TextStyle(fontSize: 11),
                ),
                          padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 0),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
                          labelPadding: EdgeInsets.zero,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
        // Checkmark icon (FR11) - Story 3.4
              Checkbox(
          value: isSelected,
          // Toggle brand selection (FR9, FR10) - Story 3.4
          // Visual feedback is immediate (<100ms)
                              onChanged: (value) {
                                provider.toggleBrandSelection(brand.id);
                                // Marka seçimi değiştiğinde konum izlemeyi yenile
                                LocationManager().refreshMonitoring();
                              },
        ),
            ],
          ),
        ),
      ),
    );
  }

  /// Build brand logo widget (Story 3.2)
  /// Shows logo image if logoUrl is available, otherwise shows icon
  Widget _buildBrandLogo(Brand brand) {
    return Container(
      width: 50,
      height: 50,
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
                width: 50,
                height: 50,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) {
                    return child;
                  }
                  return Center(
                    child: CircularProgressIndicator(
                      value: loadingProgress.expectedTotalBytes != null
                          ? loadingProgress.cumulativeBytesLoaded /
                              loadingProgress.expectedTotalBytes!
                          : null,
                      strokeWidth: 2,
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  // Fallback to icon if image fails to load
                  return Icon(
                    Icons.store,
                    color: Theme.of(context).colorScheme.primary,
                    size: 24,
                  );
                },
              ),
            )
          : Icon(
              Icons.store,
              color: Theme.of(context).colorScheme.primary,
              size: 24,
      ),
    );
  }
}

