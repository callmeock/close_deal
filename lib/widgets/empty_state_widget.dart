import 'package:flutter/material.dart';

/// Empty State Widget (Story 10.3)
/// 
/// Reusable empty state widget for displaying helpful messages when no content is available
/// Empty states include clear message, helpful suggestion, and friendly icon (Story 10.3)
/// Displays appropriate empty state (FR74) - Story 10.3
class EmptyStateWidget extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Color? iconColor;

  const EmptyStateWidget({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.iconColor,
  });

  /// Empty state for no brands (Story 10.3)
  /// 
  /// No brands: "Marka bulunamadı" with explanation (FR74) - Story 10.3
  factory EmptyStateWidget.noBrands({
    String? message,
    VoidCallback? onAction,
  }) {
    return EmptyStateWidget(
      icon: Icons.store_outlined,
      title: 'Marka bulunamadı',
      message: message ?? 'Aradığınız kriterlere uygun marka bulunamadı.\nLütfen farklı bir arama yapmayı deneyin.',
      actionLabel: onAction != null ? 'Yeniden Ara' : null,
      onAction: onAction,
    );
  }

  /// Empty state for no campaigns (Story 10.3)
  /// 
  /// No campaigns: "Yakınında kampanya yok" with suggestion to check later (FR34, FR74) - Story 10.3
  factory EmptyStateWidget.noCampaigns({
    String? message,
  }) {
    return EmptyStateWidget(
      icon: Icons.local_offer_outlined,
      title: 'Yakınında kampanya yok',
      message: message ?? 'Seçtiğiniz markaların mağazalarının yanından geçtiğinizde bildirim alacaksınız.\nDaha sonra tekrar kontrol edebilirsiniz.',
    );
  }

  /// Empty state for no selected brands (Story 10.3)
  /// 
  /// No selected brands: "Henüz marka seçmediniz" with CTA to select brands (FR35, FR74) - Story 10.3
  factory EmptyStateWidget.noSelectedBrands({
    VoidCallback? onAction,
  }) {
    return EmptyStateWidget(
      icon: Icons.store_outlined,
      title: 'Henüz marka seçmediniz',
      message: 'İlgilendiğiniz markaları seçerek kampanyalardan haberdar olun.',
      actionLabel: 'Marka Seç',
      onAction: onAction,
    );
  }

  /// Empty state for no favorites (Story 10.3)
  /// 
  /// No favorites: "Henüz favori kampanya yok" with CTA to browse campaigns (FR74) - Story 10.3
  factory EmptyStateWidget.noFavorites({
    VoidCallback? onAction,
  }) {
    return EmptyStateWidget(
      icon: Icons.favorite_border,
      title: 'Henüz favori kampanya yok',
      message: 'Beğendiğiniz kampanyaları favorilere ekleyin.',
      actionLabel: 'Kampanyaları Keşfet',
      onAction: onAction,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Friendly icon/illustration (Story 10.3)
            Icon(
              icon,
              size: 80,
              color: iconColor ?? Colors.grey[400],
            ),
            const SizedBox(height: 24),
            // Clear message explaining situation (Story 10.3)
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.grey[600],
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
            if (message != null) ...[
              const SizedBox(height: 8),
              // Helpful suggestion (Story 10.3)
              Text(
                message!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[500],
                    ),
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 24),
              // Helpful suggestion or CTA (Story 10.3)
              ElevatedButton.icon(
                onPressed: onAction,
                icon: Icon(
                  actionLabel == 'Marka Seç' 
                      ? Icons.add_shopping_cart
                      : actionLabel == 'Kampanyaları Keşfet'
                          ? Icons.explore
                          : Icons.search,
                ),
                label: Text(actionLabel!),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

