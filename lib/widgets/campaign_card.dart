import 'package:flutter/material.dart';
import '../models/campaign.dart';
import '../models/brand.dart';
import '../services/location_service.dart';
import 'package:intl/intl.dart';

/// Campaign Card Component (Story 5.3)
/// 
/// Reusable widget for displaying campaign information in a scannable card format.
/// 
/// Features:
/// - Badge (General/Exclusive) (FR29)
/// - Campaign title (FR28)
/// - Brand name (FR28)
/// - Discount percentage (FR28)
/// - Description (truncated if long) (FR28)
/// - Distance indicator (if location available)
/// - Expiration date/time (FR30)
/// - Optional campaign image
/// - Exclusive campaigns have highlighted border (orange) (FR29)
/// - Material Design 3 card styling with elevation
class CampaignCard extends StatelessWidget {
  final Campaign campaign;
  final Brand brand;
  final Store store;
  final VoidCallback? onTap;

  const CampaignCard({
    super.key,
    required this.campaign,
    required this.brand,
    required this.store,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final locationService = LocationService();
    final currentPosition = locationService.currentPosition;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      // Exclusive campaigns have highlighted border (orange) (FR29) - Story 5.3
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: campaign.isExclusive
            ? BorderSide(color: Colors.orange, width: 2)
            : BorderSide.none,
      ),
      // Card is tappable and shows hover/press feedback (Story 5.3)
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Optional: Campaign image (Story 5.3)
              if (campaign.imageUrl != null && campaign.imageUrl!.isNotEmpty) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    campaign.imageUrl!,
                    height: 150,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const SizedBox.shrink();
                    },
                  ),
                ),
                const SizedBox(height: 12),
              ],
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Badge (top left): "GENEL" (General) in purple or "ÖZEL" (Exclusive) in orange (FR29) - Story 5.3
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: campaign.isExclusive
                          ? Colors.orange.withValues(alpha: 0.2)
                          : Colors.purple.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      campaign.isExclusive ? 'ÖZEL' : 'GENEL',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: campaign.isExclusive
                            ? Colors.orange[800]
                            : Colors.purple[800],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Brand name (secondary text, Body Medium) (FR28) - Story 5.3
                        Text(
                          brand.name,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontSize: 12,
                                color: Colors.grey,
                                fontWeight: FontWeight.w500,
                              ),
                        ),
                        const SizedBox(height: 4),
                        // Campaign title (prominent, H4 Bold) (FR28) - Story 5.3
                        Text(
                          campaign.title,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ],
                    ),
                  ),
                  // Discount percentage (large, colored, H3 Bold) (FR28) - Story 5.3
                  if (campaign.discountPercentage != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '%${campaign.discountPercentage!.toInt()}',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                      ),
                    ),
                ],
              ),
              // Distance indicator with location icon (if location available) - Story 5.3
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
                            Icons.location_on,
                            size: 14,
                            color: Colors.grey[600],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${distance.toStringAsFixed(0)} m uzaklıkta',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ],
              // Description (Body Medium, truncated if long) (FR28) - Story 5.3
              if (campaign.description.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  campaign.description,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[700],
                        fontSize: 14,
                      ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              if (campaign.discountCode != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.tag, size: 16, color: Colors.grey),
                      const SizedBox(width: 8),
                      Text(
                        'Kod: ${campaign.discountCode}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 8),
              // Expiration date/time (Body Small) (FR30) - Story 5.3
              Row(
                children: [
                  Icon(Icons.access_time, size: 14, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    _formatExpirationDate(campaign.endDate),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Format expiration date/time (FR30) - Story 5.3
  /// 
  /// Uses intl package for date formatting
  /// Shows relative time if within 24 hours, otherwise shows date
  String _formatExpirationDate(DateTime endDate) {
    final now = DateTime.now();
    final difference = endDate.difference(now);

    if (difference.inDays > 0) {
      // More than 1 day remaining
      return '${difference.inDays} gün kaldı (${DateFormat('dd/MM/yyyy').format(endDate)})';
    } else if (difference.inHours > 0) {
      // More than 1 hour remaining
      return '${difference.inHours} saat kaldı';
    } else if (difference.inMinutes > 0) {
      // More than 1 minute remaining
      return '${difference.inMinutes} dakika kaldı';
    } else {
      // Expired or less than 1 minute
      return 'Süresi doldu';
    }
  }
}

