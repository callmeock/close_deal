# Future Feature: Product Price Tracking

**Status:** Planned (Not Implemented)  
**Priority:** Medium  
**Epic:** TBD

## Overview

Users will be able to add products they're interested in (e.g., PS5) to their favorites and receive notifications when:
1. The product is available at a nearby store
2. The product price matches their target price (if set)
3. The user is within geofence radius of a store with the product

## User Story

**As a user,**
**I want to track favorite products and get notified when they're available nearby,**
**So that I can purchase them at the right time and price.**

## Use Cases

### Use Case 1: Add Product to Favorites
- User searches for "PS5" or browses products
- User taps "Add to Favorites" on product
- Optionally sets target price (e.g., "Notify me if price drops below 15,000 TL")
- Product is saved to favorites list

### Use Case 2: Proximity-Based Notification
- User has PS5 in favorites
- User walks near a store (e.g., Teknosa) that has PS5 in stock
- App detects user is within geofence radius
- App checks if PS5 is available at that store
- If available and price matches target (or no target set), notification is sent:
  - "PS5 is available at Teknosa Kadıköy! Price: 14,500 TL"
  - Tapping notification opens product detail or store location

### Use Case 3: Price Drop Notification
- User has PS5 in favorites with target price: 15,000 TL
- User is not near any store
- App periodically checks prices (or receives push notification from backend)
- If price drops below 15,000 TL at any store, notification is sent:
  - "PS5 price dropped! Now 14,500 TL at MediaMarkt Şişli"

## Data Models

### Product Model
```dart
class Product {
  final String id;
  final String name;
  final String? description;
  final String? imageUrl;
  final String? category;
  final String? brandId; // Optional: brand-specific products
}
```

### ProductPrice Model
```dart
class ProductPrice {
  final String id;
  final String productId;
  final String storeId;
  final double price;
  final String? currency; // Default: 'TRY'
  final DateTime? validUntil;
  final bool isAvailable;
}
```

### FavoriteProduct Model
```dart
class FavoriteProduct {
  final String id;
  final String userId; // Empty for guest users
  final String productId;
  final double? targetPrice; // Optional: notify if price drops below this
  final DateTime createdAt;
  final DateTime? lastNotifiedAt; // Prevent notification spam
}
```

## Service Architecture

### ProductService
- `getFavoriteProducts()` - Get user's favorite products
- `addFavoriteProduct(productId, targetPrice?)` - Add product to favorites
- `removeFavoriteProduct(productId)` - Remove from favorites
- `getProductPricesAtStores(productId, storeIds)` - Get prices at specific stores
- `checkProductAvailabilityNearby(productId, location, radius)` - Check nearby availability
- `updateLastNotifiedAt(productId)` - Track notification timing

### Integration Points

1. **LocationManager**
   - Monitor user location
   - Detect when user enters geofence of stores with favorite products
   - Trigger availability check

2. **NotificationService**
   - Show product availability notifications
   - Show price drop notifications
   - Handle notification tap actions

3. **BrandService** (Future API)
   - Query product catalog
   - Query product prices at stores
   - Query product availability

## Notification Flow

### Proximity-Based Notification
```
1. User enters geofence of Store A
2. LocationManager triggers event
3. ProductService checks if Store A has any favorite products
4. If yes, check product availability and price
5. If available and price matches (or no target), send notification
6. Update lastNotifiedAt to prevent spam
```

### Price Drop Notification
```
1. Backend/API detects price change for favorite product
2. Push notification sent to app (or app polls periodically)
3. ProductService checks if price matches user's target
4. If yes, send notification
5. Update lastNotifiedAt
```

## Technical Considerations

### Performance
- Cache product prices locally
- Batch availability checks for multiple favorite products
- Limit notification frequency (e.g., max 1 per product per day)

### Privacy
- Product favorites stored locally (SharedPreferences)
- For authenticated users, sync across devices (future)

### Battery Optimization
- Only check availability when user is near stores (geofence trigger)
- Don't poll prices continuously
- Use background location efficiently

### Notification Spam Prevention
- Track `lastNotifiedAt` per favorite product
- Minimum time between notifications (e.g., 24 hours)
- User can disable product notifications per product

## UI/UX Considerations

### Product Search Screen (Future)
- Search bar for products
- Product cards with image, name, price range
- "Add to Favorites" button

### Favorites Screen Enhancement
- New tab/section: "Favorite Products"
- List of favorited products
- Show current price (if available)
- Show nearby availability indicator
- Option to set/update target price
- Option to remove from favorites

### Notification Design
- Clear product name and image
- Store name and location
- Current price
- Action button: "View Product" or "Navigate to Store"

## Implementation Phases

### Phase 1: Foundation (Current)
- ✅ Product model created
- ✅ ProductPrice model created
- ✅ FavoriteProduct model created
- ✅ ProductService skeleton created
- ⏳ Basic persistence (SharedPreferences)

### Phase 2: Product Discovery (Future)
- Product search functionality
- Product catalog integration
- Product detail screen

### Phase 3: Price Tracking (Future)
- Real-time price API integration
- Price change detection
- Price history tracking

### Phase 4: Notification Integration (Future)
- Geofence-based availability checks
- Notification triggers
- Notification UI/UX

### Phase 5: Advanced Features (Future)
- Price comparison across stores
- Price trend visualization
- Wishlist sharing

## Related Features

- **Epic 8: Favorites & Saved Content** - Campaign favorites (already implemented)
- **Epic 4: Location-Based Notifications** - Geofence notifications (already implemented)
- **Future Epic: Product Catalog** - Product search and discovery

## Notes

- This feature requires backend API for product catalog and price data
- Integration with existing LocationManager and NotificationService
- Can leverage existing geofence infrastructure
- Consider user privacy and battery impact
- MVP can start with manual product entry (user types product name)

