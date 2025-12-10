# Architecture

## Executive Summary

Close Deal is a Flutter-based cross-platform mobile application implementing a location-aware campaign notification system. The architecture follows a layered service-oriented pattern with Provider-based state management, singleton services for cross-cutting concerns, and local-first data persistence. The app leverages background location monitoring, geofencing, and local notifications to deliver proximity-triggered campaign alerts to users.

## Project Initialization

This project was initialized using Flutter's standard project structure. The base architecture is established with the following command:

```bash
flutter create close_deal
```

**Starter-provided decisions:**
- Flutter framework and Dart language
- Material Design 3 support
- Cross-platform structure (iOS, Android, Web, Desktop)
- Standard Flutter project organization
- Build configuration files

## Decision Summary

| Category | Decision | Version | Affects FR Categories | Rationale |
| -------- | -------- | ------- | --------------------- | --------- |
| Mobile Framework | Flutter | 3.10.1+ | All | Cross-platform development, single codebase for iOS/Android, excellent location services support |
| State Management | Provider | 6.1.2 | UI State, Brand Selection, Favorites | Simple, lightweight, recommended by Flutter team, good for MVVM pattern |
| Location Services | Geolocator | 13.0.1 | Location Services, Geofencing | Comprehensive location APIs, background location support, geofencing capabilities |
| Local Storage | SharedPreferences | 2.2.3 | User Preferences, Brand Selection, Onboarding | Simple key-value storage, sufficient for MVP requirements |
| Notifications | flutter_local_notifications | 17.2.2 | Notification System | Cross-platform local notifications, supports Android channels and iOS permissions |
| Authentication | Firebase Auth | 5.3.1 | User Account | Optional authentication, Google Sign-In support, cloud sync capability |
| Maps | google_maps_flutter | 2.8.0 | Map Visualization | Native map integration, marker support, location display |
| HTTP Client | http | 1.2.1 | API Communication | Simple HTTP client, sufficient for MVP API calls |
| JSON Serialization | json_annotation | 4.9.0 | Data Models | Code generation for type-safe JSON serialization |
| Background Tasks | workmanager | 0.5.2 | Background Location | Background task execution for location monitoring |
| Service Pattern | Singleton | N/A | All Services | Ensures single instance, easy access, consistent state |
| Architecture Pattern | Layered Service-Oriented | N/A | All | Clear separation: Models → Services → Providers → UI |

## Project Structure

```
close_deal/
├── android/                    # Android platform configuration
│   ├── app/
│   │   ├── build.gradle.kts
│   │   └── src/main/
│   │       ├── AndroidManifest.xml
│   │       └── kotlin/
│   └── build.gradle.kts
├── ios/                        # iOS platform configuration
│   ├── Runner/
│   │   ├── AppDelegate.swift
│   │   ├── Info.plist
│   │   └── Assets.xcassets/
│   └── Podfile
├── lib/                        # Main application code
│   ├── main.dart              # App entry point, initialization
│   ├── models/                # Data models
│   │   ├── brand.dart         # Brand and Store models
│   │   └── campaign.dart      # Campaign model
│   ├── services/              # Business logic layer
│   │   ├── app_preferences.dart      # User preferences storage
│   │   ├── auth_service.dart         # Authentication logic
│   │   ├── brand_service.dart         # Brand and campaign data
│   │   ├── favorites_service.dart     # Favorites management
│   │   ├── location_service.dart      # Location monitoring
│   │   ├── location_manager.dart      # Location lifecycle management
│   │   └── notification_service.dart  # Notification handling
│   ├── providers/             # State management (MVVM ViewModels)
│   │   ├── auth_provider.dart
│   │   ├── brand_provider.dart
│   │   └── favorites_provider.dart
│   └── screens/               # UI layer (Views)
│       ├── home_screen.dart
│       ├── intro_screen.dart
│       ├── brand_selection_screen.dart
│       ├── campaign_detail_screen.dart
│       ├── favorites_screen.dart
│       ├── map_screen.dart
│       ├── profile_screen.dart
│       ├── profile_creation_screen.dart
│       ├── login_screen.dart
│       └── language_selection_screen.dart
├── test/                      # Unit and widget tests
│   └── widget_test.dart
├── docs/                      # Documentation
│   ├── prd.md
│   └── architecture.md
├── pubspec.yaml               # Dependencies and project config
└── analysis_options.yaml      # Dart analyzer configuration
```

## FR Category to Architecture Mapping

| FR Category | Architecture Component | Location |
| ----------- | ---------------------- | -------- |
| User Account & Authentication | AuthService, AuthProvider, LoginScreen | `lib/services/auth_service.dart`, `lib/providers/auth_provider.dart`, `lib/screens/login_screen.dart` |
| Brand Selection & Management | BrandService, BrandProvider, BrandSelectionScreen | `lib/services/brand_service.dart`, `lib/providers/brand_provider.dart`, `lib/screens/brand_selection_screen.dart` |
| Location Services & Geofencing | LocationService, LocationManager | `lib/services/location_service.dart`, `lib/services/location_manager.dart` |
| Campaign Discovery & Display | BrandService, BrandProvider, CampaignDetailScreen | `lib/services/brand_service.dart`, `lib/providers/brand_provider.dart`, `lib/screens/campaign_detail_screen.dart` |
| Notification System | NotificationService | `lib/services/notification_service.dart` |
| Map & Location Visualization | MapScreen, Google Maps integration | `lib/screens/map_screen.dart` |
| Favorites & Saved Content | FavoritesService, FavoritesProvider, FavoritesScreen | `lib/services/favorites_service.dart`, `lib/providers/favorites_provider.dart`, `lib/screens/favorites_screen.dart` |
| User Preferences & Settings | AppPreferences, ProfileScreen | `lib/services/app_preferences.dart`, `lib/screens/profile_screen.dart` |
| Onboarding & First Experience | IntroScreen, AppPreferences | `lib/screens/intro_screen.dart`, `lib/services/app_preferences.dart` |
| Data Management & Offline Support | BrandService (cached data), SharedPreferences | `lib/services/brand_service.dart` |

## Technology Stack Details

### Core Technologies

**Flutter Framework (3.10.1+)**
- Cross-platform mobile development
- Material Design 3 support
- Hot reload for rapid development
- Native performance

**Dart Language (3.10.1+)**
- Strong typing with null safety
- Async/await for asynchronous operations
- Stream support for reactive programming

**Provider (6.1.2)**
- State management solution
- ChangeNotifier pattern
- Dependency injection via Provider widget tree
- Scoped state updates

**Geolocator (13.0.1)**
- Location services abstraction
- Background location monitoring
- Geofencing support
- Distance calculations

**SharedPreferences (2.2.3)**
- Key-value local storage
- Platform-specific implementations
- Synchronous and asynchronous APIs

**Firebase Core (3.6.0) & Firebase Auth (5.3.1)**
- Optional cloud services
- Google Sign-In integration
- User session management
- Cloud data synchronization (future)

**Google Maps Flutter (2.8.0)**
- Native map rendering
- Marker and overlay support
- Location display
- Platform-specific implementations

### Integration Points

**Service Layer → Provider Layer**
- Services expose business logic methods
- Providers wrap services and manage UI state
- Providers notify listeners on state changes

**Provider Layer → UI Layer**
- Screens consume providers via `Provider.of<T>(context)` or `Consumer<T>`
- UI rebuilds automatically on provider state changes
- Providers handle loading and error states

**Location Service → Notification Service**
- LocationService detects store proximity
- Triggers callback (`onStoreEntered`)
- Main.dart wires LocationService → BrandService → NotificationService

**Brand Service → Local Storage**
- Selected brands persisted via SharedPreferences
- Campaign data cached in memory (MVP)
- Future: API integration for dynamic data

**Models → Services**
- Services use model classes (Brand, Store, Campaign)
- JSON serialization via `fromJson`/`toJson` methods
- Type-safe data handling

## Implementation Patterns

These patterns ensure consistent implementation across all AI agents:

### Service Pattern (Singleton)

**Convention**: All services use singleton pattern with factory constructor

**Example**:
```dart
class BrandService {
  static final BrandService _instance = BrandService._internal();
  factory BrandService() => _instance;
  BrandService._internal();
  
  // Service methods...
}
```

**Enforcement**: All services MUST follow this pattern for consistency and easy access

### Provider Pattern (ChangeNotifier)

**Convention**: Providers extend `ChangeNotifier` and call `notifyListeners()` on state changes

**Example**:
```dart
class BrandProvider with ChangeNotifier {
  List<Brand> _brands = [];
  bool _isLoading = false;
  
  List<Brand> get brands => _brands;
  bool get isLoading => _isLoading;
  
  Future<void> loadBrands() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      _brands = await _brandService.getAllBrands();
    } catch (e) {
      // Handle error
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
```

**Enforcement**: All providers MUST use ChangeNotifier pattern and notify listeners on state changes

### Error Handling Pattern

**Convention**: Services return nullable types or throw exceptions; Providers catch and store error state

**Example**:
```dart
// Service level
Future<Position?> getCurrentLocation() async {
  try {
    return await Geolocator.getCurrentPosition(...);
  } catch (e) {
    debugPrint('Location error: $e');
    return null; // Return null on error
  }
}

// Provider level
Future<void> loadBrands() async {
  _isLoading = true;
  _error = null;
  notifyListeners();
  
  try {
    _brands = await _brandService.getAllBrands();
  } catch (e) {
    _error = e.toString(); // Store error for UI display
  } finally {
    _isLoading = false;
    notifyListeners();
  }
}
```

**Enforcement**: Services handle errors gracefully; Providers expose error state to UI

### Model Serialization Pattern

**Convention**: Models implement `fromJson` factory and `toJson` method

**Example**:
```dart
class Brand {
  final String id;
  final String name;
  
  Brand({required this.id, required this.name});
  
  factory Brand.fromJson(Map<String, dynamic> json) {
    return Brand(
      id: json['id'] as String,
      name: json['name'] as String,
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }
}
```

**Enforcement**: All models MUST implement JSON serialization for API integration

### File Naming Conventions

**Convention**: snake_case for file names, matching class names

**Examples**:
- `brand_service.dart` → `BrandService` class
- `brand_provider.dart` → `BrandProvider` class
- `home_screen.dart` → `HomeScreen` widget
- `campaign_detail_screen.dart` → `CampaignDetailScreen` widget

**Enforcement**: File names MUST match class/widget names in snake_case

### Directory Organization

**Convention**: Feature-based organization with clear layer separation

**Structure**:
- `models/` - Data models only
- `services/` - Business logic, no UI dependencies
- `providers/` - State management, depends on services
- `screens/` - UI widgets, depends on providers

**Enforcement**: Code MUST be placed in appropriate layer directory

### Widget Naming

**Convention**: Screen widgets use descriptive names ending with "Screen"

**Examples**:
- `HomeScreen`, `BrandSelectionScreen`, `CampaignDetailScreen`

**Enforcement**: Screen widgets MUST end with "Screen" suffix

### State Management Access

**Convention**: Use `Provider.of<T>(context)` for one-time access, `Consumer<T>` for reactive updates

**Example**:
```dart
// One-time access
final brandProvider = Provider.of<BrandProvider>(context, listen: false);
brandProvider.loadBrands();

// Reactive access
Consumer<BrandProvider>(
  builder: (context, provider, child) {
    if (provider.isLoading) return CircularProgressIndicator();
    return BrandList(brands: provider.brands);
  },
)
```

**Enforcement**: Use appropriate Provider access pattern based on need

## Consistency Rules

### Naming Conventions

**Files**: snake_case (`brand_service.dart`, `home_screen.dart`)
**Classes**: PascalCase (`BrandService`, `HomeScreen`)
**Variables/Methods**: camelCase (`selectedBrands`, `loadBrands()`)
**Constants**: camelCase with `_` prefix (`_keyOnboardingCompleted`)
**Private Members**: camelCase with `_` prefix (`_isLoading`, `_brands`)

### Code Organization

**Layer Separation**:
- Models: Pure data classes, no business logic
- Services: Business logic, no UI dependencies
- Providers: State management, UI-aware but no direct UI
- Screens: UI widgets, consume providers

**Import Organization**:
1. Flutter/Dart SDK imports
2. Package imports (third-party)
3. Local imports (relative paths)

**Example**:
```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/brand.dart';
import '../services/brand_service.dart';
```

### Error Handling

**Service Level**: Return nullable types or throw exceptions, log errors with `debugPrint`
**Provider Level**: Catch exceptions, store in `_error` field, notify listeners
**UI Level**: Display error messages from provider error state, show retry options

**Error Display Pattern**:
```dart
if (provider.error != null) {
  return ErrorWidget(message: provider.error!);
}
```

### Logging Strategy

**Convention**: Use `debugPrint()` for development logging, no production logging yet

**Example**:
```dart
debugPrint('Location error: $e');
debugPrint('Store entered: ${store.name}');
```

**Enforcement**: Use `debugPrint()` for all debug logging (not `print()`)

### Date/Time Handling

**Convention**: Use `DateTime` class, ISO 8601 strings for serialization

**Example**:
```dart
// Serialization
'startDate': startDate.toIso8601String()

// Deserialization
startDate: DateTime.parse(json['startDate'] as String)
```

**Enforcement**: All date/time fields MUST use ISO 8601 format for JSON

## Data Architecture

### Data Models

**Brand Model** (`lib/models/brand.dart`):
```dart
class Brand {
  final String id;
  final String name;
  final String logoUrl;
  final String category;
  final List<Store> stores;
}
```

**Store Model** (`lib/models/brand.dart`):
```dart
class Store {
  final String id;
  final String brandId;
  final String name;
  final double latitude;
  final double longitude;
  final String address;
  final double radius; // Default: 100.0 meters
}
```

**Campaign Model** (`lib/models/campaign.dart`):
```dart
class Campaign {
  final String id;
  final String brandId;
  final String storeId;
  final String title;
  final String description;
  final double? discountPercentage;
  final String? discountCode;
  final DateTime startDate;
  final DateTime endDate;
  final String? imageUrl;
  final bool isExclusive;
  
  bool get isActive => DateTime.now().isAfter(startDate) && DateTime.now().isBefore(endDate);
}
```

**Product Model** (`lib/models/product.dart`) - Future Feature:
```dart
class Product {
  final String id;
  final String name;
  final String? description;
  final String? imageUrl;
  final String? category;
  final String? brandId; // Optional: brand-specific products
}

class ProductPrice {
  final String id;
  final String productId;
  final String storeId;
  final double price;
  final String? currency; // Default: 'TRY'
  final bool isAvailable;
}

class FavoriteProduct {
  final String id;
  final String productId;
  final double? targetPrice; // Optional: notify if price drops below this
  final DateTime createdAt;
  final DateTime? lastNotifiedAt; // Prevent notification spam
}
```

### Data Relationships

- **Brand** → **Store** (One-to-Many): Each brand has multiple stores
- **Store** → **Campaign** (One-to-Many): Each store can have multiple campaigns
- **Brand** → **Campaign** (One-to-Many): Campaigns belong to brands via store relationship

### Data Persistence

**Local Storage (MVP)**:
- Selected brands: `SharedPreferences` key `'selected_brands'` (List<String>)
- Onboarding status: `SharedPreferences` key `'onboarding_completed'` (bool)
- User language: `SharedPreferences` key `'language'` (String)
- User profile: `SharedPreferences` keys `'user_name'`, `'user_email'` (String)

**In-Memory Cache**:
- Brand catalog: Cached in `BrandService._allBrands`
- Campaign data: Cached in `BrandService._campaigns`
- Current location: Cached in `LocationService._currentPosition`

**Future API Integration**:
- REST API endpoints for brands, stores, campaigns
- Cloud sync for user preferences
- Real-time campaign updates

## API Contracts

### Current MVP (Hardcoded Data)

**Brand Service Methods**:
- `Future<List<Brand>> getAllBrands()` - Returns all available brands
- `Future<List<Brand>> getBrandsByCategory(String category)` - Filter by category
- `Future<List<String>> getCategories()` - Get unique categories
- `Future<List<Campaign>> getCampaignsForStore(String storeId)` - Get active campaigns for store
- `Future<List<Campaign>> getCampaignsForBrand(String brandId)` - Get active campaigns for brand
- `Future<void> saveSelectedBrands(List<String> brandIds)` - Persist user selections
- `Future<List<String>> getSelectedBrands()` - Retrieve user selections
- `Future<List<Brand>> getSelectedBrandsData()` - Get full brand objects for selected IDs

### Future API Structure (Post-MVP)

**Base URL**: `https://api.closedeal.com/v1` (TBD)

**Endpoints**:
- `GET /brands` - List all brands
- `GET /brands/{id}` - Get brand details
- `GET /brands/{id}/stores` - Get stores for brand
- `GET /stores/{id}/campaigns` - Get active campaigns for store
- `GET /campaigns/{id}` - Get campaign details
- `POST /users/selected-brands` - Update user's selected brands
- `GET /users/selected-brands` - Get user's selected brands

**Response Format**:
```json
{
  "data": [...],
  "error": null
}
```

**Error Format**:
```json
{
  "data": null,
  "error": {
    "code": "ERROR_CODE",
    "message": "Human-readable error message"
  }
}
```

## Security Architecture

### Authentication

**Current**: Optional Firebase Auth with Google Sign-In
- Guest mode supported (no account required)
- Optional account creation for cross-device sync

**Future**: 
- Token-based authentication
- Secure token storage
- Session management

### Data Privacy

**Location Data**:
- Stored locally only (not transmitted to servers)
- Used only for geofencing calculations
- No location history persisted

**User Preferences**:
- Stored locally in SharedPreferences
- Optional cloud sync with user consent
- No PII transmitted without authentication

### Permission Handling

**Location Permissions**:
- Request foreground location first
- Request background location with clear explanation
- Handle denial gracefully with informative messages
- Guide users to settings if needed

**Notification Permissions**:
- Request on first launch
- Handle denial gracefully
- Explain value proposition

### Secure Storage

**Current**: SharedPreferences (not encrypted, sufficient for MVP)
**Future**: Encrypted storage for sensitive data (tokens, PII)

## Performance Considerations

### Location Monitoring

**Update Frequency**:
- Active monitoring: Every 10 seconds when app is active
- Background: Adaptive based on movement (via LocationManager)
- Geofence check: On each location update

**Optimization**:
- Batch distance calculations
- Cache current position
- Stop monitoring when no brands selected

### Battery Optimization

**Strategies**:
- Use significant location changes when possible
- Adaptive monitoring based on user movement
- Respect device battery saver modes
- Stop monitoring when app backgrounded (unless explicitly enabled)

### UI Performance

**Loading States**:
- Show loading indicators during async operations
- Cache data to minimize API calls
- Lazy load campaign details

**List Performance**:
- Use ListView.builder for large lists
- Implement pagination for future API integration
- Cache rendered widgets where appropriate

### Memory Management

**Singleton Services**: Single instance reduces memory footprint
**Provider Disposal**: Providers disposed when not in use
**Image Caching**: Future: Implement image caching for brand logos

## Deployment Architecture

### Build Targets

**Primary**: iOS and Android mobile apps
**Secondary**: Web and Desktop (future)

### Build Configuration

**Android**:
- Minimum SDK: 21 (Android 5.0)
- Target SDK: Latest stable
- Build tool: Gradle with Kotlin DSL

**iOS**:
- Minimum version: iOS 13.0
- Deployment target: Latest stable
- Build tool: Xcode with CocoaPods

### Release Process

**Development**: Debug builds with hot reload
**Staging**: Release builds for testing
**Production**: Signed release builds for app stores

**Build Commands**:
```bash
# Android
flutter build apk --release
flutter build appbundle --release

# iOS
flutter build ios --release
```

### App Store Deployment

**Android**: Google Play Store
- APK or App Bundle format
- Required: App signing, privacy policy, store listing

**iOS**: Apple App Store
- IPA format
- Required: App signing, App Store Connect setup, privacy policy

## Development Environment

### Prerequisites

- Flutter SDK 3.10.1 or higher
- Dart SDK 3.10.1 or higher
- Android Studio / Xcode (for platform-specific builds)
- Git for version control

### Setup Commands

```bash
# Clone repository
git clone <repo-url>
cd close_deal

# Install dependencies
flutter pub get

# Run on connected device/emulator
flutter run

# Run tests
flutter test

# Build for Android
flutter build apk

# Build for iOS (macOS only)
flutter build ios
```

### Environment Variables

**Current**: None required for MVP
**Future**: 
- Firebase configuration files (`google-services.json`, `GoogleService-Info.plist`)
- API keys for Google Maps
- Backend API endpoints

### Development Tools

- Flutter DevTools for debugging
- VS Code / Android Studio for IDE
- Flutter Inspector for widget debugging
- Dart Analyzer for static analysis

## Architecture Decision Records (ADRs)

### ADR-001: Flutter Framework Selection

**Decision**: Use Flutter for cross-platform mobile development
**Rationale**: Single codebase for iOS/Android, excellent location services support, Material Design 3, hot reload for rapid development
**Alternatives Considered**: React Native, Native development
**Consequences**: Platform-specific code required for some features (notifications, background tasks)

### ADR-002: Provider for State Management

**Decision**: Use Provider package for state management
**Rationale**: Recommended by Flutter team, simple and lightweight, good for MVVM pattern, sufficient for MVP needs
**Alternatives Considered**: Riverpod, Bloc, Redux
**Consequences**: May need migration to more powerful solution if app grows complex

### ADR-003: Singleton Service Pattern

**Decision**: Use singleton pattern for all services
**Rationale**: Ensures single instance, easy access throughout app, consistent state management
**Alternatives Considered**: Dependency injection container, factory pattern
**Consequences**: Testing may require mocking, but singleton pattern is testable

### ADR-004: Local-First Data Architecture

**Decision**: Use SharedPreferences and in-memory caching for MVP
**Rationale**: No backend required for MVP, faster development, works offline, sufficient for demo data
**Alternatives Considered**: SQLite, Firebase Firestore, REST API from start
**Consequences**: Future migration to API will require refactoring, but MVP validates concept quickly

### ADR-005: Background Location Monitoring

**Decision**: Use Geolocator with periodic checks (10 seconds) for geofencing
**Rationale**: Simple implementation, sufficient accuracy for MVP, works on both platforms
**Alternatives Considered**: Native geofencing APIs, background location services
**Consequences**: May consume more battery than native geofencing, but acceptable for MVP

### ADR-006: Optional Authentication

**Decision**: Make authentication optional, support guest mode
**Rationale**: Lower barrier to entry, faster onboarding, users can try app without account
**Alternatives Considered**: Required authentication, social-only auth
**Consequences**: Cross-device sync requires account, but MVP focuses on core value proposition

---

_Generated by BMAD Decision Architecture Workflow v1.0_
_Date: 2025-01-27_
_For: Developer_

