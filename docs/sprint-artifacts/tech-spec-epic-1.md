# Epic Technical Specification: MVP - Core Location-Based Campaign Notification System

Date: 2025-01-27
Author: Developer
Epic ID: 1
Status: Draft

---

## Overview

This epic implements the complete MVP (Minimum Viable Product) for Close Deal, a location-based mobile application that connects consumers with nearby retail campaigns and discounts. The core value proposition is **proximity-triggered discovery** - users select their favorite brands and receive automatic notifications when they are near stores offering active campaigns, creating serendipitous shopping opportunities without active searching.

The MVP establishes the foundational architecture and core features that validate the location-based notification concept. This includes brand selection and management, location services with geofencing, campaign discovery and display, notification system, user onboarding, and essential UI screens. All functionality operates offline-first with local data storage, using hardcoded demo data to validate the concept before backend integration.

The implementation follows a layered service-oriented architecture with Provider-based state management, singleton services for cross-cutting concerns, and local-first data persistence using SharedPreferences. The app leverages Flutter's cross-platform capabilities, Geolocator for location services, and flutter_local_notifications for proximity-triggered alerts.

## Objectives and Scope

### In-Scope

**Core MVP Features:**
- Brand selection and management (browse, search, filter, select/deselect brands)
- Location services integration (foreground and background permissions, current location detection)
- Geofencing system (proximity monitoring, configurable 100m radius, background monitoring)
- Campaign discovery and display (active campaigns for selected brands, campaign details, filtering)
- Notification system (geofence-triggered notifications, campaign details in notifications, duplicate prevention)
- User onboarding (introduction screens, permission flows, language selection, profile creation)
- Essential UI screens (home, brand selection, campaign detail, map, favorites, profile)
- Offline-first data management (local storage, cached brand/campaign data)
- Basic error handling and loading states
- Guest mode (no account required)
- Optional authentication (Google Sign-In via Firebase Auth)

**Technical Scope:**
- Flutter cross-platform app (iOS 13.0+, Android API 21+)
- Local data storage using SharedPreferences
- Hardcoded demo data (3-5 brands, multiple stores each, demo campaigns)
- Material Design 3 UI components
- Turkish and English language support
- Basic accessibility (font scaling, color contrast, touch targets)

### Out-of-Scope

**Post-MVP Features:**
- Backend API integration (real-time campaign updates, dynamic brand catalog)
- Push notifications (FCM/APNS)
- Social features (sharing, friend activity)
- AI-powered recommendations
- Advanced map features (route planning, store hours, photos, reviews)
- Campaign management portal for brands
- Loyalty program integration
- Analytics and crash reporting services
- Dark theme support
- Screen reader support (deferred to future)
- Pagination/lazy loading for large datasets
- Encrypted storage for sensitive data

## System Architecture Alignment

This epic aligns with the established layered service-oriented architecture pattern defined in the Architecture document. The implementation follows the **Models → Services → Providers → UI** separation, ensuring clear boundaries and maintainability.

**Architecture Components Utilized:**

- **Service Layer (Singleton Pattern)**: All business logic encapsulated in singleton services (`BrandService`, `LocationService`, `NotificationService`, `AuthService`, `FavoritesService`, `AppPreferences`)
- **Provider Layer (ChangeNotifier Pattern)**: State management via Provider package (`BrandProvider`, `AuthProvider`, `FavoritesProvider`) managing UI state and coordinating with services
- **UI Layer**: Screen widgets consuming providers via `Provider.of<T>()` or `Consumer<T>` widgets
- **Model Layer**: Data models (`Brand`, `Store`, `Campaign`) with JSON serialization support

**Architecture Constraints:**
- All services MUST use singleton pattern with factory constructor
- All providers MUST extend `ChangeNotifier` and call `notifyListeners()` on state changes
- Error handling: Services return nullable types or throw exceptions; Providers catch and store error state
- File naming: snake_case for files matching PascalCase class names
- Directory organization: Clear layer separation (models/, services/, providers/, screens/)

**Integration Points:**
- LocationService → NotificationService: LocationService detects store proximity and triggers `onStoreEntered` callback, which main.dart wires to NotificationService
- BrandService → Local Storage: Selected brands persisted via SharedPreferences, campaign data cached in memory
- Provider → UI: Screens consume providers reactively, UI rebuilds automatically on state changes

**Technology Stack Alignment:**
- Flutter 3.10.1+ (cross-platform framework)
- Provider 6.1.2 (state management)
- Geolocator 13.0.1 (location services)
- SharedPreferences 2.2.3 (local storage)
- flutter_local_notifications 17.2.2 (notifications)
- Firebase Core 3.6.0 & Firebase Auth 5.3.1 (optional authentication)
- google_maps_flutter 2.8.0 (map visualization)

## Detailed Design

### Services and Modules

| Service/Module | Responsibility | Inputs | Outputs | Owner/File |
|----------------|----------------|--------|---------|-----------|
| **BrandService** | Brand and campaign data management, selected brands persistence | Brand queries, selected brand IDs | List<Brand>, List<Campaign>, List<String> (selected IDs) | `lib/services/brand_service.dart` |
| **LocationService** | Location monitoring, geofencing, proximity detection | Current position, store locations, selected brands | Position, distance calculations, geofence entry events | `lib/services/location_service.dart` |
| **LocationManager** | Location lifecycle management, permission handling | App lifecycle events, permission states | Permission status, location stream | `lib/services/location_manager.dart` |
| **NotificationService** | Local notification creation and management | Campaign data, store info, notification payloads | Notification display, notification tap handling | `lib/services/notification_service.dart` |
| **AuthService** | Authentication logic (optional), session management | Credentials, Google Sign-In tokens | User session, auth state | `lib/services/auth_service.dart` |
| **FavoritesService** | Favorite campaigns management | Campaign IDs | List<Campaign> (favorites), persistence state | `lib/services/favorites_service.dart` |
| **AppPreferences** | User preferences storage (language, onboarding status, profile) | Preference keys and values | Stored preferences, user settings | `lib/services/app_preferences.dart` |
| **BrandProvider** | UI state for brands and campaigns, coordinates BrandService | User actions (select brand, load brands) | Loading states, brand lists, campaign lists, error states | `lib/providers/brand_provider.dart` |
| **AuthProvider** | UI state for authentication | Login/logout actions | Auth state, user info, loading/error states | `lib/providers/auth_provider.dart` |
| **FavoritesProvider** | UI state for favorites | Add/remove favorite actions | Favorites list, loading/error states | `lib/providers/favorites_provider.dart` |

### Data Models and Contracts

**Brand Model** (`lib/models/brand.dart`):
```dart
class Brand {
  final String id;              // Unique brand identifier
  final String name;            // Brand display name
  final String logoUrl;         // Brand logo image URL
  final String category;        // Brand category (e.g., "Fashion", "Electronics")
  final List<Store> stores;     // List of store locations for this brand
  
  // JSON serialization
  factory Brand.fromJson(Map<String, dynamic> json);
  Map<String, dynamic> toJson();
}
```

**Store Model** (`lib/models/brand.dart`):
```dart
class Store {
  final String id;              // Unique store identifier
  final String brandId;         // Parent brand ID
  final String name;            // Store display name
  final double latitude;         // Store latitude coordinate
  final double longitude;        // Store longitude coordinate
  final String address;         // Store physical address
  final double radius;          // Geofence radius in meters (default: 100.0)
  
  // JSON serialization
  factory Store.fromJson(Map<String, dynamic> json);
  Map<String, dynamic> toJson();
}
```

**Campaign Model** (`lib/models/campaign.dart`):
```dart
class Campaign {
  final String id;              // Unique campaign identifier
  final String brandId;         // Parent brand ID
  final String storeId;         // Associated store ID
  final String title;           // Campaign title
  final String description;     // Campaign description
  final double? discountPercentage;  // Discount percentage (nullable)
  final String? discountCode;   // Discount code (nullable)
  final DateTime startDate;     // Campaign start date/time
  final DateTime endDate;       // Campaign end date/time
  final String? imageUrl;       // Campaign image URL (nullable)
  final bool isExclusive;       // Whether campaign is app-exclusive
  
  // Computed property
  bool get isActive => DateTime.now().isAfter(startDate) && 
                       DateTime.now().isBefore(endDate);
  
  // JSON serialization
  factory Campaign.fromJson(Map<String, dynamic> json);
  Map<String, dynamic> toJson();
}
```

**Data Relationships:**
- **Brand** → **Store**: One-to-Many (each brand has multiple stores)
- **Store** → **Campaign**: One-to-Many (each store can have multiple campaigns)
- **Brand** → **Campaign**: One-to-Many (via store relationship)

**Local Storage Schema (SharedPreferences):**
- `'selected_brands'`: `List<String>` - Array of selected brand IDs (JSON encoded)
- `'onboarding_completed'`: `bool` - Whether user completed onboarding
- `'language'`: `String` - User's preferred language ("tr" or "en")
- `'user_name'`: `String` - User's name (optional, for profile)
- `'user_email'`: `String` - User's email (optional, for profile)
- `'favorite_campaigns'`: `List<String>` - Array of favorite campaign IDs (JSON encoded)

### APIs and Interfaces

**BrandService Interface** (`lib/services/brand_service.dart`):
```dart
class BrandService {
  // Brand operations
  Future<List<Brand>> getAllBrands();
  Future<List<Brand>> getBrandsByCategory(String category);
  Future<List<String>> getCategories();
  Future<Brand?> getBrandById(String brandId);
  
  // Campaign operations
  Future<List<Campaign>> getCampaignsForStore(String storeId);
  Future<List<Campaign>> getCampaignsForBrand(String brandId);
  Future<List<Campaign>> getActiveCampaigns();
  Future<Campaign?> getCampaignById(String campaignId);
  
  // Selected brands persistence
  Future<void> saveSelectedBrands(List<String> brandIds);
  Future<List<String>> getSelectedBrands();
  Future<List<Brand>> getSelectedBrandsData();
}
```

**LocationService Interface** (`lib/services/location_service.dart`):
```dart
class LocationService {
  // Permission handling
  Future<bool> requestLocationPermission();
  Future<bool> requestBackgroundLocationPermission();
  Future<LocationPermission> checkLocationPermission();
  
  // Location operations
  Future<Position?> getCurrentLocation();
  Stream<Position> getPositionStream();
  
  // Geofencing
  void startMonitoringStores(List<Store> stores, Function(Store) onStoreEntered);
  void stopMonitoring();
  double calculateDistance(Position position, Store store);
  bool isWithinGeofence(Position position, Store store);
}
```

**NotificationService Interface** (`lib/services/notification_service.dart`):
```dart
class NotificationService {
  // Permission handling
  Future<bool> requestNotificationPermission();
  Future<bool> checkNotificationPermission();
  
  // Notification operations
  Future<void> showCampaignNotification(Campaign campaign, Store store);
  Future<void> showStoreProximityNotification(Store store);
  void handleNotificationTap(String? payload);
  void cancelNotification(int notificationId);
}
```

**AuthService Interface** (`lib/services/auth_service.dart`):
```dart
class AuthService {
  // Authentication operations
  Future<User?> signInWithGoogle();
  Future<void> signOut();
  User? getCurrentUser();
  Stream<User?> getAuthStateChanges();
  bool get isAuthenticated;
}
```

**FavoritesService Interface** (`lib/services/favorites_service.dart`):
```dart
class FavoritesService {
  Future<void> addFavorite(String campaignId);
  Future<void> removeFavorite(String campaignId);
  Future<List<String>> getFavoriteIds();
  Future<List<Campaign>> getFavoriteCampaigns();
  Future<bool> isFavorite(String campaignId);
}
```

**AppPreferences Interface** (`lib/services/app_preferences.dart`):
```dart
class AppPreferences {
  Future<void> setOnboardingCompleted(bool completed);
  Future<bool> isOnboardingCompleted();
  Future<void> setLanguage(String language);
  Future<String> getLanguage();
  Future<void> setUserName(String name);
  Future<String?> getUserName();
  Future<void> setUserEmail(String email);
  Future<String?> getUserEmail();
}
```

**Error Handling:**
- Services return nullable types (`Future<T?>`) or throw exceptions
- Providers catch exceptions and store in `_error` field
- UI displays error messages from provider error state

### Workflows and Sequencing

**1. App Initialization Flow:**
```
main.dart
  → Initialize Firebase (if auth enabled)
  → Initialize NotificationService
  → Initialize LocationService
  → Check onboarding status (AppPreferences)
  → Route to IntroScreen (if not completed) or HomeScreen
```

**2. Onboarding Flow:**
```
IntroScreen
  → Display introduction slides
  → Language selection (AppPreferences.setLanguage)
  → Brand selection tutorial
  → Request location permission (LocationService.requestLocationPermission)
  → Request background location permission (LocationService.requestBackgroundLocationPermission)
  → Request notification permission (NotificationService.requestNotificationPermission)
  → Optional profile creation (ProfileCreationScreen)
  → Mark onboarding complete (AppPreferences.setOnboardingCompleted)
  → Navigate to HomeScreen
```

**3. Brand Selection Flow:**
```
HomeScreen → BrandSelectionScreen
  → BrandProvider.loadBrands() → BrandService.getAllBrands()
  → Display brands with search/filter
  → User selects/deselects brands
  → BrandProvider.selectBrand() → BrandService.saveSelectedBrands()
  → Update LocationService monitoring (startMonitoringStores with new selected brands)
  → Return to HomeScreen with updated selected brands
```

**4. Location Monitoring Flow:**
```
LocationService (Background)
  → Periodic location updates (every 10 seconds when active, adaptive in background)
  → Calculate distance to all stores of selected brands
  → Check if within geofence (isWithinGeofence)
  → If entered geofence: trigger onStoreEntered callback
  → Main.dart wires callback → BrandService.getCampaignsForStore()
  → If active campaigns exist: NotificationService.showCampaignNotification()
  → If no campaigns: NotificationService.showStoreProximityNotification()
  → Prevent duplicate notifications (cooldown mechanism)
```

**5. Campaign Discovery Flow:**
```
HomeScreen
  → BrandProvider.loadCampaigns() → BrandService.getActiveCampaigns()
  → Filter campaigns for selected brands
  → Display campaign cards
  → User taps campaign card
  → Navigate to CampaignDetailScreen
  → Display full campaign details (title, description, discount, code, expiration)
```

**6. Notification Tap Flow:**
```
Notification Tap
  → NotificationService.handleNotificationTap(payload)
  → Extract campaign ID from payload
  → Navigate to CampaignDetailScreen with campaign ID
  → BrandProvider.loadCampaign() → BrandService.getCampaignById()
  → Display campaign details
```

**7. Favorites Flow:**
```
CampaignDetailScreen
  → User taps favorite button
  → FavoritesProvider.addFavorite() → FavoritesService.addFavorite()
  → Persist to SharedPreferences
  → Update UI (show filled favorite icon)
  
FavoritesScreen
  → FavoritesProvider.loadFavorites() → FavoritesService.getFavoriteCampaigns()
  → Display favorite campaigns list
  → User removes favorite
  → FavoritesProvider.removeFavorite() → FavoritesService.removeFavorite()
```

**8. Map View Flow:**
```
MapScreen
  → LocationService.getCurrentLocation()
  → BrandService.getSelectedBrandsData()
  → Extract store locations from selected brands
  → Display Google Maps with user location
  → Add markers for each store
  → User taps marker → Show store info
  → Option to navigate to CampaignDetailScreen if campaigns available
```

## Non-Functional Requirements

### Performance

**Location Monitoring Performance:**
- Location checks occur every 10 seconds when app is active (PRD Section: Performance Requirements)
- Background location updates optimized to minimize battery impact (adaptive based on movement)
- Geofence calculations complete within 100ms (Architecture: Performance Considerations)
- Location accuracy: Within 50m for geofencing purposes (PRD: Location Monitoring Performance)

**App Performance:**
- App launch time: <2 seconds on mid-range devices (PRD: App Performance)
- Screen transitions: Smooth 60fps animations (PRD: App Performance)
- List scrolling: Smooth performance with 100+ items without lag (PRD: App Performance)
- Campaign list rendering: <500ms for 50 campaigns (PRD: App Performance)
- Brand list rendering: <300ms for 100 brands (PRD: App Performance)

**Battery Optimization:**
- Background location monitoring uses efficient APIs (significant location changes when possible) (Architecture: Battery Optimization)
- Adaptive location update frequency based on movement patterns (PRD: Battery Optimization)
- Respects device battery saver modes (PRD: Battery Optimization)
- Target: <2% daily battery impact for average usage (PRD: Success Criteria)

**Memory Management:**
- Typical memory usage: <100MB (PRD: App Performance)
- Singleton services reduce memory footprint (Architecture: Memory Management)
- Providers disposed when not in use (Architecture: Memory Management)

### Security

**Data Privacy (PRD Section: Security - Data Privacy):**
- Location data stored locally on device only (not transmitted to servers without explicit user consent)
- Location data used only for geofencing calculations
- No location history persisted
- User preferences and selected brands stored locally in SharedPreferences
- Clear privacy policy explaining data usage (future: document in app)

**Permission Handling (PRD Section: Security - Permission Handling):**
- Request permissions only when needed (during onboarding)
- Provide clear explanations for permission requests (rationale text)
- Handle permission denial gracefully with informative messages
- Allow users to change permissions in device settings
- Guide users to settings if permissions denied

**Authentication Security (PRD Section: Security - Authentication Security):**
- Optional Firebase Auth with Google Sign-In (Architecture: Security Architecture)
- Guest mode supported (no account required)
- Secure token storage for authenticated users (Firebase handles token management)
- Proper session management via Firebase Auth state changes
- Secure API communication (HTTPS) when backend integrated (future)

**Secure Storage:**
- Current: SharedPreferences (not encrypted, sufficient for MVP) (Architecture: Secure Storage)
- Future: Encrypted storage for sensitive data (tokens, PII) (Architecture: Secure Storage)

### Reliability/Availability

**Offline Functionality (PRD Section: Offline Functionality):**
- Cached brand and store data available offline
- Cached campaign data available offline
- Selected brands persist locally and work offline
- Location monitoring works offline (uses cached store locations)
- Notifications can be queued and delivered when online

**Error Handling (PRD Section: Error Handling & Edge Cases):**
- App displays loading states during data fetch operations (FR71)
- App displays error messages when data loading fails (FR72)
- App provides retry mechanisms for failed operations (FR73)
- App handles empty states gracefully (no brands, no campaigns, no selected brands) (FR74)
- App handles location unavailable scenarios gracefully (FR75)
- Services return nullable types or throw exceptions; Providers catch and store error state (Architecture: Error Handling Pattern)

**Data Consistency:**
- Selected brands persist across app sessions (FR13)
- Favorite campaigns persist across app sessions (FR53)
- User preferences (language, onboarding status) persist across app sessions (FR56)
- Brand and campaign data cached in memory for fast access

**Availability:**
- App functions without network connection (offline-first architecture)
- No backend dependency for MVP (hardcoded demo data)
- Graceful degradation when location services unavailable

### Observability

**Logging Strategy (Architecture: Logging Strategy):**
- Use `debugPrint()` for development logging (not `print()`)
- Log location errors, store entry events, notification triggers
- No production logging yet (MVP scope)
- Future: Integration with crash reporting service (PRD: Future Integration Requirements)

**Required Signals:**
- Location permission state changes
- Store geofence entry events
- Notification trigger events
- Brand selection changes
- Campaign view events
- Error occurrences (location errors, data loading failures)

**Metrics (Future - Post-MVP):**
- User retention (40%+ 30-day retention target) (PRD: Success Criteria)
- Notification engagement (15%+ tap-through rate target) (PRD: Success Criteria)
- Brand selection activity (average 3+ brands per user target) (PRD: Success Criteria)
- Location accuracy (<5% false positive rate target) (PRD: Success Criteria)
- Battery impact (<2% daily battery impact target) (PRD: Success Criteria)

**Debugging Support:**
- Flutter DevTools for debugging (Architecture: Development Tools)
- Flutter Inspector for widget debugging (Architecture: Development Tools)
- Dart Analyzer for static analysis (Architecture: Development Tools)

## Dependencies and Integrations

**Core Framework:**
- `flutter` (SDK): ^3.10.1 - Cross-platform mobile framework
- `dart` (SDK): ^3.10.1 - Programming language

**State Management:**
- `provider`: ^6.1.2 - State management solution (Architecture: Decision Summary)

**Location Services:**
- `geolocator`: ^13.0.1 - Location services and geofencing (Architecture: Decision Summary)
- `workmanager`: ^0.5.2 - Background task execution for location monitoring (Architecture: Decision Summary)

**Notifications:**
- `flutter_local_notifications`: ^17.2.2 - Cross-platform local notifications (Architecture: Decision Summary)

**Local Storage:**
- `shared_preferences`: ^2.2.3 - Key-value local storage (Architecture: Decision Summary)

**HTTP & Serialization:**
- `http`: ^1.2.1 - HTTP client for API calls (Architecture: Decision Summary)
- `json_annotation`: ^4.9.0 - JSON serialization annotations (Architecture: Decision Summary)

**Authentication:**
- `firebase_core`: ^3.6.0 - Firebase initialization (Architecture: Decision Summary)
- `firebase_auth`: ^5.3.1 - Firebase Authentication (Architecture: Decision Summary)
- `google_sign_in`: ^6.2.1 - Google Sign-In integration

**Maps:**
- `google_maps_flutter`: ^2.8.0 - Google Maps integration (Architecture: Decision Summary)
- `url_launcher`: ^6.3.1 - URL launching for external links

**UI Components:**
- `cupertino_icons`: ^1.0.8 - iOS-style icons
- `smooth_page_indicator`: ^1.2.0+3 - Page indicator for intro screens
- `intl`: ^0.19.0 - Internationalization support

**Development Dependencies:**
- `flutter_test` (SDK): Flutter testing framework
- `flutter_lints`: ^6.0.0 - Linting rules
- `build_runner`: ^2.4.9 - Code generation runner
- `json_serializable`: ^6.8.0 - JSON serialization code generation

**Platform-Specific Dependencies:**
- Android: Gradle with Kotlin DSL, Android SDK 21+
- iOS: CocoaPods, iOS 13.0+, Xcode

**External Services (Optional):**
- Firebase (for authentication) - Requires `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
- Google Maps API - Requires API key configuration (see GOOGLE_MAPS_SETUP.md)

**Integration Points:**
- LocationService → Geolocator: Location monitoring and geofencing
- NotificationService → flutter_local_notifications: Local notification display
- AuthService → Firebase Auth: User authentication (optional)
- BrandService → SharedPreferences: Selected brands persistence
- MapScreen → google_maps_flutter: Map visualization

## Acceptance Criteria (Authoritative)

**AC1:** User can browse all available brands in a scrollable list with search and category filtering (FR6, FR7, FR8)

**AC2:** User can select/deselect brands with visual feedback (highlighted cards, checkmarks) and see selection count (FR9, FR10, FR11, FR12)

**AC3:** Selected brands persist across app sessions and display on home screen (FR13, FR14)

**AC4:** App requests foreground and background location permissions with clear explanations (FR16, FR17)

**AC5:** App detects user's current location when permission granted and displays on map (FR18, FR48)

**AC6:** App monitors proximity to stores of selected brands in background and triggers geofence entry when within 100m radius (FR19, FR20)

**AC7:** App prevents duplicate notifications for same store visit using cooldown mechanism (FR21)

**AC8:** App resets store visit status when user moves 1.5x radius away from store (FR22)

**AC9:** App displays active campaigns for selected brands on home screen with details (title, description, discount, code, expiration) (FR26, FR27, FR28)

**AC10:** App distinguishes exclusive campaigns with visual indicators (badges, icons) (FR29)

**AC11:** App filters out expired campaigns automatically (FR31)

**AC12:** App sends notification when user enters store geofence with active campaigns, displaying brand name, store name, campaign title, and discount information (FR37, FR38)

**AC13:** Notification includes discount code if available and distinguishes exclusive campaigns (FR39, FR40)

**AC14:** User can tap notification to open app and view campaign details (FR42)

**AC15:** App handles location and notification permission denial gracefully with informative messages (FR24, FR44)

**AC16:** App displays map screen with markers for stores of selected brands and user's current location (FR45, FR46, FR48, FR49)

**AC17:** User can save campaigns to favorites and view saved favorites in favorites screen (FR50, FR51)

**AC18:** Favorite campaigns persist across app sessions (FR53)

**AC19:** App displays introduction screens on first launch explaining app value and guides through brand selection (FR58, FR59, FR60)

**AC20:** App requests location and notification permissions during onboarding with clear explanations (FR61, FR62)

**AC21:** App tracks onboarding completion status and skips onboarding for returning users (FR63, FR64)

**AC22:** User can select preferred language (Turkish/English) and language selection persists across app sessions (FR55, FR56, FR57)

**AC23:** App functions offline with cached brand and campaign data (FR67)

**AC24:** App displays loading states during data fetch operations and error messages when loading fails (FR71, FR72)

**AC25:** App handles empty states gracefully (no brands, no campaigns, no selected brands) (FR74)

**AC26:** App handles location unavailable scenarios gracefully (FR75)

**AC27:** User can use app without creating account (guest mode) (FR1)

**AC28:** User can optionally create account using Google Sign-In (FR2)

**AC29:** User can log in and maintain session across app restarts (FR3)

**AC30:** User can log out of account (FR4)

## Traceability Mapping

| AC | PRD Spec Section | Architecture Component | Implementation File | Test Idea |
|----|------------------|------------------------|---------------------|-----------|
| AC1 | FR6, FR7, FR8 | BrandService, BrandProvider, BrandSelectionScreen | `lib/services/brand_service.dart`, `lib/providers/brand_provider.dart`, `lib/screens/brand_selection_screen.dart` | Test brand list display, search functionality, category filtering |
| AC2 | FR9, FR10, FR11, FR12 | BrandProvider, BrandSelectionScreen | `lib/providers/brand_provider.dart`, `lib/screens/brand_selection_screen.dart` | Test brand selection/deselection, visual feedback, count display |
| AC3 | FR13, FR14 | BrandService, BrandProvider, HomeScreen | `lib/services/brand_service.dart`, `lib/providers/brand_provider.dart`, `lib/screens/home_screen.dart` | Test persistence across app restarts, home screen display |
| AC4 | FR16, FR17 | LocationService, LocationManager | `lib/services/location_service.dart`, `lib/services/location_manager.dart` | Test permission request flow, explanation text |
| AC5 | FR18, FR48 | LocationService, MapScreen | `lib/services/location_service.dart`, `lib/screens/map_screen.dart` | Test current location detection, map display |
| AC6 | FR19, FR20 | LocationService, LocationManager | `lib/services/location_service.dart`, `lib/services/location_manager.dart` | Test background monitoring, geofence entry detection |
| AC7 | FR21 | LocationService, NotificationService | `lib/services/location_service.dart`, `lib/services/notification_service.dart` | Test duplicate notification prevention |
| AC8 | FR22 | LocationService | `lib/services/location_service.dart` | Test store visit reset logic |
| AC9 | FR26, FR27, FR28 | BrandService, BrandProvider, HomeScreen | `lib/services/brand_service.dart`, `lib/providers/brand_provider.dart`, `lib/screens/home_screen.dart` | Test campaign display, filtering, detail display |
| AC10 | FR29 | BrandProvider, CampaignDetailScreen | `lib/providers/brand_provider.dart`, `lib/screens/campaign_detail_screen.dart` | Test exclusive campaign visual indicators |
| AC11 | FR31 | BrandService | `lib/services/brand_service.dart` | Test expired campaign filtering |
| AC12 | FR37, FR38 | LocationService, NotificationService | `lib/services/location_service.dart`, `lib/services/notification_service.dart` | Test notification trigger, content display |
| AC13 | FR39, FR40 | NotificationService | `lib/services/notification_service.dart` | Test discount code inclusion, exclusive campaign messaging |
| AC14 | FR42 | NotificationService, CampaignDetailScreen | `lib/services/notification_service.dart`, `lib/screens/campaign_detail_screen.dart` | Test notification tap handling, navigation |
| AC15 | FR24, FR44 | LocationService, NotificationService | `lib/services/location_service.dart`, `lib/services/notification_service.dart` | Test permission denial handling, error messages |
| AC16 | FR45, FR46, FR48, FR49 | MapScreen, Google Maps | `lib/screens/map_screen.dart` | Test map display, markers, location centering |
| AC17 | FR50, FR51 | FavoritesService, FavoritesProvider, FavoritesScreen | `lib/services/favorites_service.dart`, `lib/providers/favorites_provider.dart`, `lib/screens/favorites_screen.dart` | Test favorite add/remove, favorites screen display |
| AC18 | FR53 | FavoritesService | `lib/services/favorites_service.dart` | Test favorites persistence |
| AC19 | FR58, FR59, FR60 | IntroScreen, BrandSelectionScreen | `lib/screens/intro_screen.dart`, `lib/screens/brand_selection_screen.dart` | Test intro screens, brand selection tutorial |
| AC20 | FR61, FR62 | LocationService, NotificationService, IntroScreen | `lib/services/location_service.dart`, `lib/services/notification_service.dart`, `lib/screens/intro_screen.dart` | Test permission requests during onboarding |
| AC21 | FR63, FR64 | AppPreferences, IntroScreen | `lib/services/app_preferences.dart`, `lib/screens/intro_screen.dart` | Test onboarding completion tracking, skip logic |
| AC22 | FR55, FR56, FR57 | AppPreferences | `lib/services/app_preferences.dart` | Test language selection, persistence, content display |
| AC23 | FR67 | BrandService | `lib/services/brand_service.dart` | Test offline functionality with cached data |
| AC24 | FR71, FR72 | BrandProvider, All Providers | `lib/providers/brand_provider.dart`, All provider files | Test loading states, error message display |
| AC25 | FR74 | All Screens | All screen files | Test empty state displays |
| AC26 | FR75 | LocationService | `lib/services/location_service.dart` | Test location unavailable error handling |
| AC27 | FR1 | AuthService, App Flow | `lib/services/auth_service.dart`, `lib/main.dart` | Test guest mode functionality |
| AC28 | FR2 | AuthService, LoginScreen | `lib/services/auth_service.dart`, `lib/screens/login_screen.dart` | Test Google Sign-In flow |
| AC29 | FR3 | AuthService, AuthProvider | `lib/services/auth_service.dart`, `lib/providers/auth_provider.dart` | Test session persistence |
| AC30 | FR4 | AuthService | `lib/services/auth_service.dart` | Test logout functionality |

## Risks, Assumptions, Open Questions

### Risks

**R1: Battery Drain from Background Location Monitoring**
- **Risk:** Continuous background location monitoring may drain device battery
- **Mitigation:** Use efficient location APIs (significant location changes when possible), adaptive monitoring based on movement, respect battery saver modes, target <2% daily battery impact
- **Impact:** High - Core feature depends on background monitoring
- **Status:** Mitigated through architecture decisions (Architecture: Battery Optimization)

**R2: Location Permission Denial**
- **Risk:** Users may deny location permissions, breaking core functionality
- **Mitigation:** Provide clear explanations for permission requests, handle denial gracefully with informative messages, guide users to settings
- **Impact:** High - Core feature requires location permissions
- **Status:** Mitigated through UX design (PRD: Permission Handling)

**R3: Geofencing Accuracy Issues**
- **Risk:** False positive notifications when user is not actually near store (<5% target)
- **Mitigation:** Use 100m radius with configurable per-store settings, implement cooldown mechanism, reset logic when user moves away
- **Impact:** Medium - Affects user trust and engagement
- **Status:** Mitigated through geofence design (PRD: Location Accuracy)

**R4: Platform-Specific Implementation Differences**
- **Risk:** iOS and Android handle background location and notifications differently
- **Mitigation:** Use cross-platform packages (Geolocator, flutter_local_notifications), follow platform-specific guidelines, test on both platforms
- **Impact:** Medium - Requires platform-specific testing
- **Status:** Mitigated through package selection (Architecture: Decision Summary)

**R5: Hardcoded Data Limitations**
- **Risk:** MVP uses hardcoded demo data, may not scale or represent real-world scenarios
- **Mitigation:** Use realistic demo data (3-5 brands, multiple stores), design data models for future API integration, validate concept before backend integration
- **Impact:** Low - MVP scope, future migration planned
- **Status:** Accepted risk for MVP (Architecture: ADR-004)

### Assumptions

**A1:** Users will grant location permissions after understanding value proposition
- **Rationale:** Clear explanations and onboarding flow designed to build trust
- **Validation:** User testing during MVP validation

**A2:** Hardcoded demo data (3-5 brands, multiple stores) is sufficient for MVP validation
- **Rationale:** MVP focuses on validating concept, not production scale
- **Validation:** Demo data should represent realistic scenarios

**A3:** SharedPreferences is sufficient for MVP local storage needs
- **Rationale:** Simple key-value storage sufficient for selected brands, preferences, favorites
- **Validation:** Architecture decision (ADR-004) validates this approach

**A4:** Users will select 3+ brands on average (success metric)
- **Rationale:** Based on product research and user behavior assumptions
- **Validation:** Track during MVP testing

**A5:** Flutter packages (Geolocator, flutter_local_notifications) will handle platform differences adequately
- **Rationale:** Packages are well-maintained and widely used
- **Validation:** Testing on both iOS and Android platforms

### Open Questions

**Q1:** What is the optimal geofence radius for different store types?
- **Current:** Default 100m, configurable per store
- **Next Step:** User testing to determine optimal radius, may vary by store type (mall vs standalone)

**Q2:** How should notification frequency be limited to prevent notification fatigue?
- **Current:** Cooldown mechanism prevents duplicates for same store visit
- **Next Step:** Consider time-based limits (e.g., max notifications per day) in future iterations

**Q3:** Should we implement notification preferences (quiet hours, notification types) in MVP?
- **Current:** Out of scope for MVP
- **Next Step:** Evaluate user feedback, add in post-MVP if needed

**Q4:** How should we handle campaign expiration notifications?
- **Current:** Campaigns filtered out automatically when expired
- **Next Step:** Consider notifying users of expiring favorites in future iterations

**Q5:** What is the optimal location update frequency for battery vs accuracy trade-off?
- **Current:** 10 seconds when active, adaptive in background
- **Next Step:** Monitor battery impact and adjust based on real-world usage data

## Test Strategy Summary

### Test Levels

**Unit Tests:**
- Service layer: Test business logic in isolation (BrandService, LocationService, NotificationService, etc.)
- Provider layer: Test state management logic, error handling
- Model layer: Test JSON serialization/deserialization
- Utility functions: Test distance calculations, geofence logic, date/time handling

**Widget Tests:**
- Screen widgets: Test UI rendering, user interactions, provider integration
- Component widgets: Test reusable components (brand cards, campaign cards, etc.)
- Navigation: Test screen transitions and routing

**Integration Tests:**
- Service-to-service integration: Test LocationService → NotificationService flow
- Provider-to-service integration: Test Provider → Service coordination
- End-to-end user flows: Test complete user journeys (onboarding, brand selection, notification receipt)

**Platform-Specific Tests:**
- iOS: Test background location, notification permissions, app lifecycle
- Android: Test background location, notification channels, battery optimization

### Test Coverage

**Critical Paths (100% Coverage Required):**
- Brand selection and persistence
- Location monitoring and geofence detection
- Notification triggering and display
- Campaign filtering and display
- Permission handling (location, notifications)
- Onboarding flow

**Acceptance Criteria Coverage:**
- All 30 acceptance criteria must have corresponding tests
- Traceability: Each AC mapped to test cases (see Traceability Mapping section)

**Edge Cases:**
- Permission denial scenarios
- Location unavailable scenarios
- Empty states (no brands, no campaigns, no selected brands)
- Network errors (future API integration)
- App lifecycle events (backgrounding, foregrounding)
- Battery saver mode behavior

### Test Frameworks

**Flutter Testing:**
- `flutter_test` package for unit and widget tests
- `integration_test` package for end-to-end tests
- Mockito for mocking services and dependencies

**Test Organization:**
- Mirror source structure: `test/services/`, `test/providers/`, `test/screens/`
- Test files: `*_test.dart` naming convention
- Group related tests using `group()` function

### Test Data

**Mock Data:**
- Hardcoded demo brands and stores (3-5 brands, multiple stores each)
- Demo campaigns with various states (active, expired, exclusive)
- Mock location data (Position objects with various coordinates)
- Mock permission states (granted, denied, restricted)

**Test Scenarios:**
- Happy path: Normal user flow from onboarding to notification receipt
- Permission denied: User denies location/notification permissions
- No brands selected: User hasn't selected any brands
- No campaigns: Selected brands have no active campaigns
- Offline mode: App functions with cached data only

### Performance Testing

**Location Monitoring:**
- Test geofence calculation performance (<100ms target)
- Test location update frequency (10 seconds when active)
- Test battery impact (monitor during extended testing)

**UI Performance:**
- Test list rendering performance (100+ brands, 50+ campaigns)
- Test screen transition smoothness (60fps target)
- Test app launch time (<2 seconds target)

### Accessibility Testing

**Basic Accessibility:**
- Test font scaling support
- Test color contrast (sufficient for readability)
- Test touch target sizes (44x44 points minimum)
- Future: Screen reader support testing

### Test Execution

**Development:**
- Run unit tests: `flutter test`
- Run widget tests: `flutter test test/widget_test.dart`
- Run specific test file: `flutter test test/services/brand_service_test.dart`

**CI/CD (Future):**
- Automated test execution on pull requests
- Test coverage reporting
- Platform-specific test execution (iOS, Android)

### Test Strategy Summary

**MVP Testing Focus:**
1. **Core Functionality:** Brand selection, location monitoring, notifications (highest priority)
2. **User Flows:** Onboarding, brand selection, campaign discovery, notification receipt
3. **Error Handling:** Permission denial, location unavailable, empty states
4. **Persistence:** Selected brands, favorites, preferences persist across sessions
5. **Performance:** Location monitoring efficiency, UI responsiveness

**Post-MVP Testing:**
- Backend API integration testing
- Push notification testing
- Analytics and crash reporting validation
- Performance monitoring and optimization

