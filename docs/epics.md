# Close Deal - Epic Breakdown

**Author:** Developer
**Date:** 2025-01-27
**Project Level:** standard

---

## Overview

This document provides the complete epic and story breakdown for Close Deal, decomposing the requirements from the [PRD](./prd.md) into implementable stories.

**Living Document Notice:** This document incorporates context from PRD, UX Design Specification, and Architecture documents.

---

## Workflow Mode

**Mode:** CREATE (Initial Creation)

**Available Context:**
- ✅ PRD (required) - 75 functional requirements
- ✅ UX Design Specification - Interaction patterns, component specs, user flows
- ✅ Architecture - Technical decisions, patterns, data models

---

## Functional Requirements Inventory

**FR1:** Users can use the app without creating an account (guest mode)
**FR2:** Users can optionally create an account using email or social authentication (Google Sign-In)
**FR3:** Users can log in and maintain session across app restarts
**FR4:** Users can log out of their account
**FR5:** User preferences (selected brands) sync across devices when logged in
**FR6:** Users can browse all available brands in a scrollable list
**FR7:** Users can search brands by name or category
**FR8:** Users can filter brands by category using filter chips
**FR9:** Users can select brands by tapping brand cards or checkboxes
**FR10:** Users can deselect previously selected brands
**FR11:** Users can see visual indication of selected brands (highlighted cards, checkmarks)
**FR12:** Users can see count of selected brands
**FR13:** Selected brands persist across app sessions
**FR14:** Users can view their selected brands in a horizontal scrollable list on home screen
**FR15:** Users can access brand selection screen from multiple entry points (home screen, app bar)
**FR16:** App can request foreground location permission
**FR17:** App can request background location permission with clear explanation
**FR18:** App can detect user's current location when permission granted
**FR19:** App monitors proximity to stores of selected brands in background
**FR20:** App triggers geofence entry when user is within store radius (default 100m)
**FR21:** App prevents duplicate notifications for same store visit (cooldown mechanism)
**FR22:** App resets store visit status when user moves sufficiently far from store (1.5x radius)
**FR23:** App updates location monitoring when user changes selected brands
**FR24:** App handles location permission denial gracefully with informative messages
**FR25:** App handles location services disabled state with guidance to enable
**FR26:** App displays active campaigns for selected brands on home screen
**FR27:** App filters campaigns to show only those for selected brands
**FR28:** App displays campaign details: title, description, brand name, discount percentage, discount code, expiration date
**FR29:** App distinguishes exclusive campaigns with visual indicators (badges, icons)
**FR30:** App shows campaign expiration dates and times
**FR31:** App filters out expired campaigns automatically
**FR32:** Users can view detailed campaign information by tapping campaign cards
**FR33:** Campaign detail screen shows full campaign information including discount codes
**FR34:** App displays "no campaigns" state when no active campaigns available
**FR35:** App displays "no selected brands" state when user hasn't selected brands yet
**FR36:** App requests notification permission on first launch
**FR37:** App sends notification when user enters store geofence with active campaigns
**FR38:** Notification displays brand name, store name, campaign title, and discount information
**FR39:** Notification includes discount code if available
**FR40:** Notification distinguishes exclusive campaigns with special messaging
**FR41:** App sends general store proximity notification if no active campaigns available
**FR42:** Users can tap notification to open app and view campaign details
**FR43:** App prevents duplicate notifications for same store within same visit session
**FR44:** App handles notification permission denial gracefully
**FR45:** Users can view map screen showing nearby stores
**FR46:** Map displays markers for stores of selected brands
**FR47:** Users can tap map markers to see store information
**FR48:** Map shows user's current location when available
**FR49:** Map centers on user location or shows relevant area with stores
**FR50:** Users can save campaigns to favorites
**FR51:** Users can view saved favorite campaigns in favorites screen
**FR52:** Users can remove campaigns from favorites
**FR53:** Favorite campaigns persist across app sessions
**FR54:** Users can view their profile information
**FR55:** Users can select preferred language (Turkish/English)
**FR56:** Language selection persists across app sessions
**FR57:** App displays content in selected language
**FR58:** App displays introduction screens on first launch
**FR59:** Introduction screens explain app value and how it works
**FR60:** App guides users through brand selection in onboarding
**FR61:** App requests location permission during onboarding with clear explanation
**FR62:** App requests notification permission during onboarding
**FR63:** App tracks onboarding completion status
**FR64:** App skips onboarding for returning users
**FR65:** App caches brand and store data locally
**FR66:** App caches campaign data locally
**FR67:** App functions offline with cached data
**FR68:** App syncs data when online connection available
**FR69:** Selected brands stored locally and persist offline
**FR70:** App handles network errors gracefully with user-friendly messages
**FR71:** App displays loading states during data fetch operations
**FR72:** App displays error messages when data loading fails
**FR73:** App provides retry mechanisms for failed operations
**FR74:** App handles empty states (no brands, no campaigns, no selected brands)
**FR75:** App handles location unavailable scenarios gracefully

---

## Proposed Epic Structure

Based on natural groupings that deliver user value, the following epic structure is proposed:

### Epic 1: Foundation & Project Setup
**Goal:** Establish project infrastructure, core dependencies, and development environment
**FR Coverage:** Infrastructure needs for all FRs
**Value:** Enables all subsequent development work

### Epic 2: User Onboarding & First Experience
**Goal:** Guide new users through app setup, permissions, and initial brand selection
**FR Coverage:** FR58-FR64, FR16-FR17, FR36, FR55-FR57
**Value:** Users understand app value and complete initial setup

### Epic 3: Brand Selection & Management
**Goal:** Enable users to discover, select, and manage their favorite brands
**FR Coverage:** FR6-FR15, FR69
**Value:** Users can personalize their experience by selecting brands they care about

### Epic 4: Location Services & Geofencing
**Goal:** Implement location monitoring and proximity detection for store geofencing
**FR Coverage:** FR16-FR25
**Value:** App can detect when users are near stores and trigger notifications

### Epic 5: Campaign Discovery & Display
**Goal:** Display active campaigns for selected brands with filtering and detail views
**FR Coverage:** FR26-FR35, FR65-FR68
**Value:** Users can discover and view relevant campaigns

### Epic 6: Notification System
**Goal:** Deliver proximity-triggered notifications for campaigns and store proximity
**FR Coverage:** FR36-FR44
**Value:** Users receive timely alerts when near stores with deals

### Epic 7: Map Visualization
**Goal:** Show nearby stores on interactive map with user location
**FR Coverage:** FR45-FR49
**Value:** Users can visualize store locations and plan visits

### Epic 8: Favorites & Saved Content
**Goal:** Allow users to save campaigns for later reference
**FR Coverage:** FR50-FR53
**Value:** Users can bookmark campaigns they want to revisit

### Epic 9: User Profile & Preferences
**Goal:** Provide user profile management and language preferences
**FR Coverage:** FR1-FR5, FR54-FR57
**Value:** Users can manage account and preferences

### Epic 10: Error Handling & Edge Cases
**Goal:** Handle all error scenarios, empty states, and edge cases gracefully
**FR Coverage:** FR70-FR75
**Value:** App provides robust, user-friendly experience in all scenarios

---

## FR Coverage Map

**Epic 1 (Foundation):** Infrastructure needs for all FRs
**Epic 2 (Onboarding):** FR58-FR64, FR16-FR17, FR36, FR55-FR57
**Epic 3 (Brand Selection):** FR6-FR15, FR69
**Epic 4 (Location Services):** FR16-FR25
**Epic 5 (Campaign Discovery):** FR26-FR35, FR65-FR68
**Epic 6 (Notifications):** FR36-FR44
**Epic 7 (Map):** FR45-FR49
**Epic 8 (Favorites):** FR50-FR53
**Epic 9 (Profile):** FR1-FR5, FR54-FR57
**Epic 10 (Error Handling):** FR70-FR75

**Validation:** All 75 FRs are mapped to at least one epic.

---

## Epic Breakdown

---

## Epic 1: Foundation & Project Setup

**Goal:** Establish project infrastructure, core dependencies, and development environment to enable all subsequent development work.

**FR Coverage:** Infrastructure needs for all FRs

**Value:** Enables all subsequent development work

### Story 1.1: Project Setup & Core Dependencies

As a developer,
I want the Flutter project initialized with all required dependencies and proper project structure,
So that I have a solid foundation for building the app.

**Acceptance Criteria:**

**Given** a new Flutter project workspace
**When** I initialize the project
**Then** the project has:
- Flutter SDK 3.10.1+ configured
- `pubspec.yaml` with all required dependencies:
  - `provider: ^6.1.2` for state management
  - `geolocator: ^13.0.1` for location services
  - `shared_preferences: ^2.2.3` for local storage
  - `flutter_local_notifications: ^17.2.2` for notifications
  - `firebase_core: ^3.6.0` and `firebase_auth: ^5.3.1` for authentication
  - `google_maps_flutter: ^2.8.0` for map visualization
  - `http: ^1.2.1` for API communication
  - `json_annotation: ^4.9.0` for JSON serialization
  - `workmanager: ^0.5.2` for background tasks
- Proper directory structure: `lib/models/`, `lib/services/`, `lib/providers/`, `lib/screens/`
- `analysis_options.yaml` configured for Dart analyzer
- Platform-specific configurations (Android `build.gradle.kts`, iOS `Podfile`)

**And** all dependencies can be installed successfully with `flutter pub get`
**And** the project builds without errors on both iOS and Android

**Prerequisites:** None (first story)

**Technical Notes:**
- Follow Flutter project structure conventions
- Ensure all dependencies are compatible with Flutter 3.10.1+
- Configure platform-specific permissions in `AndroidManifest.xml` and `Info.plist`
- Set up Material Design 3 theme configuration
- Reference: Architecture document section "Project Initialization"

---

## Epic 2: User Onboarding & First Experience

**Goal:** Guide new users through app setup, permissions, and initial brand selection so they understand app value and complete initial setup.

**FR Coverage:** FR58-FR64, FR16-FR17, FR36, FR55-FR57

**Value:** Users understand app value and complete initial setup

### Story 2.1: Introduction Screens & Onboarding Flow

As a first-time user,
I want to see introduction screens explaining the app's value proposition,
So that I understand what the app does and why I should use it.

**Acceptance Criteria:**

**Given** a user launches the app for the first time
**When** onboarding hasn't been completed
**Then** the app displays:
- Welcome screen with app logo and tagline "Yakınındaki fırsatları keşfet" (Discover nearby deals)
- 2-3 value proposition screens explaining:
  - Passive discovery of nearby deals
  - Brand-based personalization
  - Proximity-triggered notifications
- Smooth page transitions (slide animations)
- "Devam Et" (Continue) button on each screen
- Skip option available

**And** the app tracks onboarding completion status in `SharedPreferences` with key `'onboarding_completed'`
**And** returning users skip directly to home screen (FR64)

**Prerequisites:** Story 1.1 (Project Setup)

**Technical Notes:**
- Create `IntroScreen` widget in `lib/screens/intro_screen.dart`
- Use `PageView` with `PageController` for swipeable screens
- Store onboarding status via `AppPreferences` service
- Check onboarding status in `main.dart` to route appropriately
- UX Reference: UX Design Specification section 5.1 "First Launch & Onboarding"

### Story 2.2: Language Selection

As a user,
I want to select my preferred language (Turkish/English),
So that the app displays content in my language.

**Acceptance Criteria:**

**Given** a user is in onboarding flow
**When** they reach the language selection screen
**Then** the app displays:
- Language selection screen with Turkish/English toggle
- Visual indication of selected language (highlighted option)
- "Devam Et" (Continue) button

**And** when user selects a language:
- Language preference is saved to `SharedPreferences` with key `'language'` (FR56)
- App immediately displays content in selected language (FR57)
- Selection persists across app sessions (FR56)

**And** default language is Turkish if no selection made

**Prerequisites:** Story 2.1 (Introduction Screens)

**Technical Notes:**
- Create `LanguageSelectionScreen` widget
- Implement localization support using Flutter's `intl` package or manual string management
- Store language preference via `AppPreferences` service
- Load language preference on app startup
- UX Reference: UX Design Specification section 5.1, step 2

### Story 2.3: Location Permission Request

As a user,
I want to understand why location permission is needed,
So that I can make an informed decision about granting it.

**Acceptance Criteria:**

**Given** a user is in onboarding flow
**When** they reach the location permission request screen
**Then** the app displays:
- Clear explanation: "Yakınındaki kampanyaları görmek için konum izni gerekli" (Location permission required to see nearby campaigns)
- Explanation of background location usage
- "İzin Ver" (Allow) and "Daha Sonra" (Later) buttons

**And** when user taps "İzin Ver":
- App requests foreground location permission (FR16)
- If granted, app requests background location permission with clear explanation (FR17)
- Permission rationale explains: "To notify you about nearby deals when you're near your favorite brand stores"

**And** if permission denied:
- App displays informative message explaining benefits (FR24)
- App provides link/guidance to device settings (FR25)
- User can continue without location (degraded experience)

**Prerequisites:** Story 2.2 (Language Selection)

**Technical Notes:**
- Use `geolocator` package to request permissions
- Handle permission states: granted, denied, deniedForever
- Store permission status for conditional UI rendering
- UX Reference: UX Design Specification section 5.1, step 6

### Story 2.4: Notification Permission Request

As a user,
I want to understand why notification permission is needed,
So that I can receive timely alerts about nearby deals.

**Acceptance Criteria:**

**Given** a user is in onboarding flow
**When** they reach the notification permission request screen
**Then** the app displays:
- Clear explanation: "Yakındayken bildirim almak için izin gerekli" (Permission required to receive notifications when nearby)
- Explanation of notification benefits
- "İzin Ver" (Allow) and "Daha Sonra" (Later) buttons

**And** when user taps "İzin Ver":
- App requests notification permission (FR36)
- Permission rationale explains: "To alert you about active campaigns when you're near stores"

**And** if permission denied:
- App displays informative message explaining benefits (FR44)
- App provides guidance to enable notifications later
- User can continue without notifications (degraded experience)

**Prerequisites:** Story 2.3 (Location Permission)

**Technical Notes:**
- Use `flutter_local_notifications` package to request permissions
- Handle permission states: granted, denied
- Store permission status for conditional notification sending
- UX Reference: UX Design Specification section 5.1, step 7

### Story 2.5: Onboarding Brand Selection Tutorial

As a first-time user,
I want guidance on how to select brands,
So that I understand how to personalize my experience.

**Acceptance Criteria:**

**Given** a user completes permission requests
**When** they reach brand selection tutorial
**Then** the app displays:
- Tutorial overlay explaining brand selection
- Visual guide showing how to select brands
- "Marka Seç" (Select Brands) button

**And** when user taps "Marka Seç":
- App navigates to brand selection screen (FR60)
- Tutorial overlay can be dismissed

**Prerequisites:** Story 2.4 (Notification Permission)

**Technical Notes:**
- Create tutorial overlay component
- Link to brand selection screen (will be implemented in Epic 3)
- UX Reference: UX Design Specification section 5.1, step 3

### Story 2.6: Onboarding Completion & Profile Creation

As a user,
I want to optionally create a profile after onboarding,
So that I can sync preferences across devices.

**Acceptance Criteria:**

**Given** a user completes onboarding steps
**When** they reach profile creation screen
**Then** the app displays:
- Optional profile creation screen
- Option to skip and continue as guest (FR1)
- Option to create account with email or Google Sign-In (FR2)

**And** when user skips:
- App marks onboarding as complete
- User lands on home screen as guest

**And** when user creates account:
- App handles authentication (basic implementation, full auth in Epic 9)
- App marks onboarding as complete
- User lands on home screen authenticated

**And** onboarding completion status is tracked (FR63)

**Prerequisites:** Story 2.5 (Brand Selection Tutorial)

**Technical Notes:**
- Create `ProfileCreationScreen` widget
- Integrate with `AuthService` for account creation
- Mark onboarding complete in `AppPreferences`
- Route to home screen after completion
- UX Reference: UX Design Specification section 5.1, step 8

---

## Epic 3: Brand Selection & Management

**Goal:** Enable users to discover, select, and manage their favorite brands so they can personalize their experience.

**FR Coverage:** FR6-FR15, FR69

**Value:** Users can personalize their experience by selecting brands they care about

### Story 3.1: Brand Data Models & Service Foundation

As a developer,
I want brand data models and service layer implemented,
So that brand data can be managed and accessed throughout the app.

**Acceptance Criteria:**

**Given** the project is set up
**When** I implement brand data models
**Then** the app has:
- `Brand` model in `lib/models/brand.dart` with:
  - `id` (String), `name` (String), `logoUrl` (String), `category` (String)
  - `stores` (List<Store>)
  - `fromJson` factory and `toJson` method
- `Store` model in `lib/models/brand.dart` with:
  - `id` (String), `brandId` (String), `name` (String)
  - `latitude` (double), `longitude` (double), `address` (String)
  - `radius` (double, default 100.0 meters)
  - `fromJson` factory and `toJson` method
- `BrandService` singleton in `lib/services/brand_service.dart` with:
  - `getAllBrands()` method returning hardcoded demo brands (3-5 brands for MVP)
  - `getBrandsByCategory(String category)` method
  - `getCategories()` method returning unique categories
  - `saveSelectedBrands(List<String> brandIds)` method persisting to SharedPreferences
  - `getSelectedBrands()` method retrieving from SharedPreferences
  - `getSelectedBrandsData()` method returning full Brand objects for selected IDs

**And** brand data is cached in memory for offline access (FR65, FR69)
**And** selected brands persist across app sessions (FR13, FR69)

**Prerequisites:** Story 1.1 (Project Setup)

**Technical Notes:**
- Follow singleton pattern for `BrandService`
- Use SharedPreferences key `'selected_brands'` for persistence (List<String>)
- Hardcode demo brands: e.g., Teknosa, MediaMarkt, Migros, CarrefourSA, Zara
- Reference: Architecture document section "Data Models" and "Data Persistence"

### Story 3.2: Brand Selection Screen - Browse & Display

As a user,
I want to browse all available brands in a scrollable list,
So that I can see what brands are available.

**Acceptance Criteria:**

**Given** a user accesses brand selection screen
**When** the screen loads
**Then** the app displays:
- Scrollable list/grid of all available brands (FR6)
- Each brand card shows:
  - Brand logo/icon
  - Brand name
  - Category label (if available)
- Smooth scrolling performance with 100+ brands (FR6)
- Loading state while brands load
- Empty state if no brands available

**And** brands are organized by category (if categories exist)
**And** list renders within 300ms for 100 brands (NFR)

**Prerequisites:** Story 3.1 (Brand Data Models)

**Technical Notes:**
- Create `BrandSelectionScreen` widget
- Use `ListView.builder` or `GridView.builder` for performance
- Implement `BrandProvider` with ChangeNotifier pattern
- Load brands via `BrandService.getAllBrands()`
- UX Reference: UX Design Specification section 5.2 "Brand Selection Flow"

### Story 3.3: Brand Search & Category Filtering

As a user,
I want to search brands by name or filter by category,
So that I can quickly find brands I'm interested in.

**Acceptance Criteria:**

**Given** a user is on brand selection screen
**When** they interact with search or filters
**Then** the app provides:
- Search field at top of screen (FR7)
- Instant search results as user types (filters brands by name)
- Category filter chips below search (FR8)
- "Tümü" (All) chip to show all brands
- Active filter indication (highlighted chip)

**And** search is case-insensitive
**And** search results update instantly (<100ms response time)
**And** when category chip is tapped:
- List filters to show only brands in that category (FR8)
- Filter state persists while on screen

**Prerequisites:** Story 3.2 (Brand Selection Screen)

**Technical Notes:**
- Add search TextField with `onChanged` callback
- Implement filtering logic in `BrandProvider`
- Use `FilterChip` widgets for category filtering
- Debounce search input for performance
- UX Reference: UX Design Specification section 5.2, step 2

### Story 3.4: Brand Selection & Deselection

As a user,
I want to select and deselect brands by tapping brand cards,
So that I can choose which brands I want to follow.

**Acceptance Criteria:**

**Given** a user is viewing brand list
**When** they tap a brand card
**Then** the app:
- Toggles brand selection state (FR9, FR10)
- Shows visual indication:
  - Selected: Colored border (primary color #7B1FA2), highlighted background, checkmark icon (FR11)
  - Unselected: Gray background, no border
- Updates selected brands count display (FR12)
- Immediately saves selection to SharedPreferences (FR13)

**And** selection state persists across app sessions (FR13)
**And** visual feedback is immediate (<100ms)
**And** user can select/deselect multiple brands

**Prerequisites:** Story 3.3 (Brand Search & Filtering)

**Technical Notes:**
- Implement selection state management in `BrandProvider`
- Use `Consumer<BrandProvider>` for reactive updates
- Update SharedPreferences on each selection change
- UX Reference: UX Design Specification section 5.2, step 3 - Brand Selection Chip Component

### Story 3.5: Selected Brands Display on Home Screen

As a user,
I want to see my selected brands in a horizontal scrollable list on home screen,
So that I can quickly see which brands I'm following.

**Acceptance Criteria:**

**Given** a user has selected brands
**When** they view home screen
**Then** the app displays:
- Horizontal scrollable list of selected brands (FR14)
- Each brand chip shows:
  - Brand logo/icon (small)
  - Brand name
  - Selected state indicator
- "Marka Seç" (Select Brands) button/entry point (FR15)
- Empty state if no brands selected: "Henüz marka seçmediniz" with CTA to select

**And** list is scrollable horizontally
**And** tapping a brand chip filters campaigns (future story)
**And** tapping "Marka Seç" navigates to brand selection screen (FR15)

**Prerequisites:** Story 3.4 (Brand Selection)

**Technical Notes:**
- Create horizontal `ListView` in `HomeScreen`
- Load selected brands via `BrandProvider.getSelectedBrandsData()`
- Implement navigation to brand selection screen
- UX Reference: UX Design Specification section 5.2, step 1 - Entry Point

### Story 3.6: Brand Selection Screen Entry Points

As a user,
I want to access brand selection from multiple places in the app,
So that I can update my brand preferences easily.

**Acceptance Criteria:**

**Given** a user is using the app
**When** they want to change brand selections
**Then** the app provides entry points:
- "Marka Seç" button on home screen (FR15)
- Brand selection option in app bar/navigation (FR15)
- Accessible from profile/settings screen (future)

**And** all entry points navigate to same brand selection screen
**And** navigation preserves current screen context (can return)

**Prerequisites:** Story 3.5 (Selected Brands Display)

**Technical Notes:**
- Add navigation routes to brand selection screen
- Use Flutter Navigator for screen transitions
- UX Reference: UX Design Specification section 5.2, step 1

---

## Epic 4: Location Services & Geofencing

**Goal:** Implement location monitoring and proximity detection for store geofencing so the app can detect when users are near stores and trigger notifications.

**FR Coverage:** FR16-FR25

**Value:** App can detect when users are near stores and trigger notifications

### Story 4.1: Location Service Foundation & Permission Handling

As a developer,
I want location service infrastructure with proper permission handling,
So that the app can access device location services.

**Acceptance Criteria:**

**Given** the app needs location services
**When** I implement location service
**Then** the app has:
- `LocationService` singleton in `lib/services/location_service.dart`
- `LocationManager` singleton in `lib/services/location_manager.dart` for lifecycle management
- Methods to request foreground location permission (FR16)
- Methods to request background location permission with clear explanation (FR17)
- Permission status checking methods
- Current location caching (`_currentPosition` field)

**And** permission requests include clear rationale:
- Foreground: "To show your location on map and nearby stores"
- Background: "To notify you about nearby deals when you're near your favorite brand stores"

**And** when permission denied:
- App displays informative message explaining benefits (FR24)
- App provides guidance to enable in device settings (FR25)
- App handles gracefully without crashing

**Prerequisites:** Story 1.1 (Project Setup)

**Technical Notes:**
- Use `geolocator` package for location services
- Implement singleton pattern for services
- Handle permission states: granted, denied, deniedForever
- Reference: Architecture document section "Location Services & Geofencing"

### Story 4.2: Current Location Detection

As a user,
I want the app to detect my current location,
So that it can show nearby stores and campaigns.

**Acceptance Criteria:**

**Given** location permission is granted
**When** the app needs user's current location
**Then** the app:
- Detects user's current location using GPS/network (FR18)
- Caches location in `LocationService._currentPosition`
- Returns location with accuracy information
- Handles location unavailable scenarios gracefully (FR75)

**And** location accuracy is within 50m for geofencing purposes (NFR)
**And** when location services are disabled:
- App displays guidance message to enable location services (FR25)
- App provides link/button to device settings

**Prerequisites:** Story 4.1 (Location Service Foundation)

**Technical Notes:**
- Use `Geolocator.getCurrentPosition()` with accuracy settings
- Handle location errors (timeout, unavailable)
- Cache location to minimize API calls
- Reference: Architecture document "Location Monitoring Performance"

### Story 4.3: Background Location Monitoring

As a user,
I want the app to monitor my location in the background,
So that I receive notifications when near stores even when app is closed.

**Acceptance Criteria:**

**Given** background location permission is granted
**When** user has selected brands
**Then** the app:
- Starts background location monitoring (FR19)
- Monitors proximity to stores of selected brands (FR19)
- Uses efficient location APIs (significant location changes when possible)
- Adapts monitoring frequency based on movement (NFR - battery optimization)
- Stops monitoring when no brands selected

**And** location checks occur every 10 seconds when app is active (NFR)
**And** background updates are optimized to minimize battery impact (<2% daily) (NFR)
**And** app respects device battery saver modes

**Prerequisites:** Story 4.2 (Current Location Detection), Story 3.4 (Brand Selection)

**Technical Notes:**
- Use `Geolocator.getPositionStream()` for continuous monitoring
- Implement `LocationManager` to handle app lifecycle (foreground/background)
- Use `workmanager` package for background tasks on Android
- Reference: Architecture document "Background Location Monitoring" and "Battery Optimization"

### Story 4.4: Geofence Detection & Store Proximity

As a user,
I want the app to detect when I'm near a store,
So that it can trigger relevant notifications.

**Acceptance Criteria:**

**Given** user is moving and has selected brands
**When** user enters store geofence
**Then** the app:
- Calculates distance to each store of selected brands
- Triggers geofence entry when user is within store radius (default 100m) (FR20)
- Detects entry accurately (within 100m radius) (FR20)
- Calls callback `onStoreEntered(store)` when geofence triggered

**And** geofence calculations complete within 100ms (NFR)
**And** distance calculations use Haversine formula or efficient method
**And** app monitors all stores of selected brands simultaneously

**Prerequisites:** Story 4.3 (Background Location Monitoring)

**Technical Notes:**
- Implement distance calculation between user location and store coordinates
- Use `Geolocator.distanceBetween()` or custom Haversine formula
- Check geofence on each location update
- Reference: Architecture document "Geofence Detection"

### Story 4.5: Store Visit Cooldown & Reset Mechanism

As a user,
I want to avoid duplicate notifications for the same store visit,
So that I'm not spammed with notifications.

**Acceptance Criteria:**

**Given** user enters store geofence
**When** notification is triggered
**Then** the app:
- Marks store as "visited" with timestamp
- Prevents duplicate notifications for same store within visit session (FR21)
- Implements cooldown mechanism (e.g., 30 minutes between notifications for same store)

**And** when user moves sufficiently far from store (1.5x radius = 150m):
- App resets store visit status (FR22)
- User can receive notification again if they return

**And** cooldown state persists across app restarts (stored in SharedPreferences)

**Prerequisites:** Story 4.4 (Geofence Detection)

**Technical Notes:**
- Store visit state: `Map<String, DateTime>` keyed by storeId
- Check distance on each location update to reset state
- Persist cooldown state to SharedPreferences
- Reference: Architecture document "Store Visit Management"

### Story 4.6: Dynamic Location Monitoring Updates

As a user,
I want location monitoring to update when I change selected brands,
So that I only monitor stores for brands I care about.

**Acceptance Criteria:**

**Given** user changes selected brands
**When** brand selection is updated
**Then** the app:
- Updates location monitoring to include new brand stores (FR23)
- Stops monitoring stores for deselected brands
- Starts monitoring stores for newly selected brands
- Maintains efficient monitoring (doesn't duplicate monitoring)

**And** update happens immediately (<1 second)
**And** no location monitoring occurs when no brands selected

**Prerequisites:** Story 4.5 (Store Visit Cooldown), Story 3.4 (Brand Selection)

**Technical Notes:**
- Listen to brand selection changes in `LocationManager`
- Update monitoring list when `BrandProvider` notifies changes
- Efficiently add/remove stores from monitoring list
- Reference: Architecture document "Location Service → Notification Service"

### Story 4.7: Location Permission Denial Handling

As a user,
I want clear guidance when location permission is denied,
So that I understand how to enable it if I change my mind.

**Acceptance Criteria:**

**Given** location permission is denied
**When** app needs location services
**Then** the app:
- Displays informative message explaining benefits (FR24)
- Provides clear guidance to enable in device settings (FR25)
- Shows "Ayarlara Git" (Go to Settings) button that opens device settings
- Handles gracefully without crashing
- Continues to function with degraded experience (no location features)

**And** message is user-friendly and non-intrusive
**And** app checks permission status periodically and prompts again if appropriate

**Prerequisites:** Story 4.1 (Location Service Foundation)

**Technical Notes:**
- Use `Geolocator.openAppSettings()` to open device settings
- Display informative dialog or banner
- Check permission status on app resume
- UX Reference: UX Design Specification "Error States" section

---

## Epic 5: Campaign Discovery & Display

**Goal:** Display active campaigns for selected brands with filtering and detail views so users can discover and view relevant campaigns.

**FR Coverage:** FR26-FR35, FR65-FR68

**Value:** Users can discover and view relevant campaigns

### Story 5.1: Campaign Data Models & Service

As a developer,
I want campaign data models and service layer implemented,
So that campaign data can be managed and displayed.

**Acceptance Criteria:**

**Given** the project is set up
**When** I implement campaign data models
**Then** the app has:
- `Campaign` model in `lib/models/campaign.dart` with:
  - `id` (String), `brandId` (String), `storeId` (String)
  - `title` (String), `description` (String)
  - `discountPercentage` (double?), `discountCode` (String?)
  - `startDate` (DateTime), `endDate` (DateTime)
  - `imageUrl` (String?), `isExclusive` (bool)
  - `isActive` getter (checks if current date is between startDate and endDate)
  - `fromJson` factory and `toJson` method
- `BrandService` extended with campaign methods:
  - `getCampaignsForStore(String storeId)` - returns active campaigns for store
  - `getCampaignsForBrand(String brandId)` - returns active campaigns for brand
  - `getAllActiveCampaigns()` - returns all active campaigns
- Hardcoded demo campaigns (3-5 campaigns for MVP)
- Campaign data cached in memory (FR66)

**And** expired campaigns are automatically filtered out (FR31)
**And** campaign data persists offline (FR67)

**Prerequisites:** Story 3.1 (Brand Data Models)

**Technical Notes:**
- Follow singleton pattern for `BrandService`
- Cache campaigns in `BrandService._campaigns` List
- Implement `isActive` logic using DateTime comparison
- Reference: Architecture document section "Data Models" - Campaign Model

### Story 5.2: Campaign List Display on Home Screen

As a user,
I want to see active campaigns for my selected brands on home screen,
So that I can discover relevant deals.

**Acceptance Criteria:**

**Given** user has selected brands
**When** they view home screen
**Then** the app displays:
- List of active campaigns for selected brands (FR26)
- Campaigns filtered to show only those for selected brands (FR27)
- Campaign cards showing:
  - Campaign title (FR28)
  - Brand name (FR28)
  - Discount percentage (if available) (FR28)
  - Distance to store (if location available)
  - Campaign badge (General/Exclusive) (FR29)
- Smooth scrolling performance
- Loading state while campaigns load
- Empty state: "Yakınında kampanya yok" if no campaigns (FR34)

**And** if no brands selected:
- App displays: "Henüz marka seçmediniz" with CTA to select brands (FR35)

**And** list renders within 500ms for 50 campaigns (NFR)
**And** expired campaigns are automatically filtered out (FR31)

**Prerequisites:** Story 5.1 (Campaign Data Models), Story 3.5 (Selected Brands Display)

**Technical Notes:**
- Create campaign list in `HomeScreen`
- Use `ListView.builder` for performance
- Filter campaigns by selected brand IDs
- Calculate distance to store if location available
- UX Reference: UX Design Specification section 5.5 "Viewing Nearby Campaigns Flow"

### Story 5.3: Campaign Card Component

As a user,
I want to see campaign information in a scannable card format,
So that I can quickly understand what deals are available.

**Acceptance Criteria:**

**Given** campaigns are displayed
**When** user views campaign list
**Then** each campaign card shows:
- Badge (top left): "GENEL" (General) in purple or "ÖZEL" (Exclusive) in orange (FR29)
- Campaign title (prominent, H4 Bold) (FR28)
- Brand name (secondary text, Body Medium) (FR28)
- Discount percentage (large, colored, H3 Bold) (FR28)
- Description (Body Medium, truncated if long) (FR28)
- Distance indicator with location icon (if location available)
- Expiration date/time (Body Small) (FR30)
- Optional: Campaign image

**And** exclusive campaigns have highlighted border (orange) (FR29)
**And** card is tappable and shows hover/press feedback
**And** card follows Material Design 3 card styling with elevation

**Prerequisites:** Story 5.2 (Campaign List Display)

**Technical Notes:**
- Create reusable `CampaignCard` widget
- Use Material Design 3 `Card` widget
- Implement badge component with color coding
- Format dates using `intl` package
- UX Reference: UX Design Specification section 6.1 "Campaign Card Component"

### Story 5.4: Campaign Detail Screen

As a user,
I want to view detailed campaign information,
So that I can see all campaign details including discount codes.

**Acceptance Criteria:**

**Given** a user taps a campaign card
**When** campaign detail screen opens
**Then** the app displays:
- Full campaign title (FR33)
- Brand name and logo
- Complete description (FR33)
- Discount percentage (if available) (FR33)
- Discount code (if available) with copy button (FR33)
- Campaign expiration date and time (FR33)
- Store information (name, address, distance)
- Map option to view store location
- "Favorilere Ekle" (Add to Favorites) button
- Exclusive badge if applicable (FR29)

**And** discount code can be copied to clipboard
**And** screen is scrollable for long content
**And** back button returns to previous screen

**Prerequisites:** Story 5.3 (Campaign Card Component)

**Technical Notes:**
- Create `CampaignDetailScreen` widget
- Use `Clipboard.setData()` for copy functionality
- Implement scrollable layout with `SingleChildScrollView`
- Link to map screen (Epic 7)
- UX Reference: UX Design Specification section 5.5, step 3

### Story 5.5: Campaign Filtering & Expiration Handling

As a user,
I want to see only active, relevant campaigns,
So that I'm not confused by expired or irrelevant content.

**Acceptance Criteria:**

**Given** campaigns are loaded
**When** app displays campaigns
**Then** the app:
- Filters out expired campaigns automatically (FR31)
- Shows only campaigns for selected brands (FR27)
- Filters by proximity if location available (optional enhancement)
- Updates campaign list when expiration time passes

**And** expired campaigns are removed from display immediately
**And** campaign expiration is checked on:
- Initial load
- App resume
- Periodic refresh (every 5 minutes when app active)

**Prerequisites:** Story 5.4 (Campaign Detail Screen)

**Technical Notes:**
- Implement `isActive` check in Campaign model
- Filter campaigns in `BrandProvider` before displaying
- Use `Timer` for periodic expiration checks
- Reference: Architecture document "Campaign Model" - isActive getter

### Story 5.6: Campaign Data Caching & Offline Support

As a user,
I want the app to work offline with cached campaign data,
So that I can view campaigns even without internet connection.

**Acceptance Criteria:**

**Given** user has viewed campaigns while online
**When** app goes offline
**Then** the app:
- Displays cached campaign data (FR67)
- Functions normally with cached data (FR67)
- Shows cached campaigns on home screen
- Allows viewing campaign details from cache

**And** when app comes back online:
- App syncs campaign data (FR68)
- Updates campaign list with latest data
- Refreshes expired campaigns

**And** brand and store data is cached locally (FR65)
**And** campaign data is cached locally (FR66)
**And** cache persists across app sessions

**Prerequisites:** Story 5.5 (Campaign Filtering)

**Technical Notes:**
- Cache campaigns in `BrandService._campaigns` List
- Store cache in SharedPreferences or in-memory (for MVP)
- Implement sync logic when online
- Reference: Architecture document "Data Management & Offline Support"

---

## Epic 6: Notification System

**Goal:** Deliver proximity-triggered notifications for campaigns and store proximity so users receive timely alerts when near stores with deals.

**FR Coverage:** FR36-FR44

**Value:** Users receive timely alerts when near stores with deals

### Story 6.1: Notification Service Foundation

As a developer,
I want notification service infrastructure implemented,
So that the app can send local notifications.

**Acceptance Criteria:**

**Given** the project is set up
**When** I implement notification service
**Then** the app has:
- `NotificationService` singleton in `lib/services/notification_service.dart`
- Methods to request notification permission (FR36)
- Methods to send local notifications
- Methods to handle notification taps
- Notification channel setup (Android) with proper configuration

**And** notification permission is requested with clear explanation:
- "To alert you about active campaigns when you're near stores"

**And** when permission denied:
- App handles gracefully (FR44)
- App provides guidance to enable notifications later

**Prerequisites:** Story 1.1 (Project Setup)

**Technical Notes:**
- Use `flutter_local_notifications` package
- Create notification channels for Android (campaign notifications, proximity notifications)
- Implement singleton pattern
- Reference: Architecture document "Notification System"

### Story 6.2: Campaign Notification Triggering

As a user,
I want to receive notifications when I'm near stores with active campaigns,
So that I don't miss relevant deals.

**Acceptance Criteria:**

**Given** user enters store geofence with active campaigns
**When** geofence is triggered
**Then** the app:
- Sends notification with campaign information (FR37)
- Notification displays:
  - Brand name (FR38)
  - Store name (FR38)
  - Campaign title (FR38)
  - Discount information (FR38)
  - Discount code (if available) (FR39)
- Notification distinguishes exclusive campaigns with special messaging (FR40)
- Notification includes tap action to open app (FR42)

**And** notification appears immediately when geofence triggered
**And** notification is not sent if already sent for this store visit (handled by cooldown)

**Prerequisites:** Story 6.1 (Notification Service), Story 4.4 (Geofence Detection)

**Technical Notes:**
- Wire `LocationService.onStoreEntered` callback to `NotificationService`
- Format notification payload with campaign details
- Use notification payload to deep link to campaign detail screen
- Reference: Architecture document "Location Service → Notification Service"

### Story 6.3: General Store Proximity Notifications

As a user,
I want to receive notifications when I'm near stores even without active campaigns,
So that I know I'm near a brand I follow.

**Acceptance Criteria:**

**Given** user enters store geofence without active campaigns
**When** geofence is triggered
**Then** the app:
- Sends general store proximity notification (FR41)
- Notification displays:
  - Brand name
  - Store name
  - "Yakındasınız" (You're nearby) message
- Notification includes tap action to open app

**And** notification follows same cooldown rules as campaign notifications
**And** notification is less prominent than campaign notifications

**Prerequisites:** Story 6.2 (Campaign Notifications)

**Technical Notes:**
- Check if store has active campaigns before sending
- Send general notification if no campaigns available
- Use different notification channel/priority for general notifications

### Story 6.4: Notification Tap Handling & Deep Linking

As a user,
I want to tap notifications to view campaign details,
So that I can act on the deals I'm notified about.

**Acceptance Criteria:**

**Given** user receives a notification
**When** they tap the notification
**Then** the app:
- Opens to campaign detail screen (if campaign notification) (FR42)
- Opens to store/map view (if general proximity notification)
- Preserves notification payload data
- Handles notification tap even when app is closed

**And** deep linking works correctly:
- Campaign notifications → Campaign detail screen with campaign ID
- General notifications → Map screen centered on store

**Prerequisites:** Story 6.3 (General Store Notifications), Story 5.4 (Campaign Detail Screen)

**Technical Notes:**
- Handle notification tap in `main.dart` or `NotificationService`
- Use notification payload to route to correct screen
- Implement deep linking with Flutter Navigator
- Reference: Architecture document "Notification Handling"

### Story 6.5: Duplicate Notification Prevention

As a user,
I want to avoid duplicate notifications for the same store visit,
So that I'm not spammed with notifications.

**Acceptance Criteria:**

**Given** user enters store geofence
**When** notification is sent
**Then** the app:
- Prevents duplicate notifications for same store within visit session (FR43)
- Uses cooldown mechanism (30 minutes between notifications for same store)
- Tracks notification state per store

**And** cooldown state persists across app restarts
**And** cooldown resets when user moves far from store (1.5x radius)

**Prerequisites:** Story 6.4 (Notification Tap Handling)

**Technical Notes:**
- Integrate with `LocationService` cooldown mechanism (Story 4.5)
- Store notification sent state in SharedPreferences
- Check notification state before sending
- Reference: Architecture document "Store Visit Management"

---

## Epic 7: Map Visualization

**Goal:** Show nearby stores on interactive map with user location so users can visualize store locations and plan visits.

**FR Coverage:** FR45-FR49

**Value:** Users can visualize store locations and plan visits

### Story 7.1: Map Screen Foundation & Google Maps Integration

As a developer,
I want map screen with Google Maps integration,
So that users can see store locations visually.

**Acceptance Criteria:**

**Given** the project is set up
**When** I implement map screen
**Then** the app has:
- `MapScreen` widget in `lib/screens/map_screen.dart`
- Google Maps integration using `google_maps_flutter` package
- Map displays with proper zoom level
- Map shows user's current location when available (FR48)
- Map centers on user location or relevant area (FR49)

**And** Google Maps API key is configured for both iOS and Android
**And** map loads within 2 seconds
**And** map is interactive (pan, zoom)

**Prerequisites:** Story 1.1 (Project Setup), Story 4.2 (Current Location Detection)

**Technical Notes:**
- Configure Google Maps API key in platform-specific files
- Use `GoogleMap` widget from `google_maps_flutter`
- Request location permission before showing map
- Reference: Architecture document "Maps" section and GOOGLE_MAPS_SETUP.md

### Story 7.2: Store Markers on Map

As a user,
I want to see markers for stores of my selected brands on the map,
So that I can see where stores are located.

**Acceptance Criteria:**

**Given** user has selected brands
**When** they view map screen
**Then** the app displays:
- Markers for all stores of selected brands (FR46)
- Each marker shows:
  - Store location (latitude/longitude)
  - Brand icon/color coding
- Markers are clearly visible and distinguishable
- Map shows relevant area with all store markers visible (FR49)

**And** markers update when brand selection changes
**And** markers are clickable/tappable (FR47)

**Prerequisites:** Story 7.1 (Map Screen Foundation), Story 3.4 (Brand Selection)

**Technical Notes:**
- Use `Marker` widgets from `google_maps_flutter`
- Load stores from `BrandService` for selected brands
- Create markers with custom icons/colors per brand
- Update markers when `BrandProvider` notifies changes
- UX Reference: UX Design Specification section 5.5, step 4

### Story 7.3: Store Information on Marker Tap

As a user,
I want to see store information when I tap a map marker,
So that I can learn about the store.

**Acceptance Criteria:**

**Given** user views map with store markers
**When** they tap a marker
**Then** the app displays:
- Store information overlay/bottom sheet showing:
  - Store name (FR47)
  - Brand name
  - Store address (FR47)
  - Distance from user (if location available)
  - Active campaigns count (if any)
- Option to view campaigns for this store
- Option to get directions (opens navigation app)

**And** overlay can be dismissed
**And** multiple markers can be tapped sequentially

**Prerequisites:** Story 7.2 (Store Markers)

**Technical Notes:**
- Use `onTap` callback on `Marker` widget
- Display `BottomSheet` or `Dialog` with store info
- Calculate distance using location service
- Link to campaign list filtered by store
- UX Reference: UX Design Specification section 5.5, step 4

### Story 7.4: User Location Display & Map Centering

As a user,
I want to see my current location on the map,
So that I can understand my position relative to stores.

**Acceptance Criteria:**

**Given** location permission is granted
**When** user views map screen
**Then** the app:
- Shows user's current location with blue dot/marker (FR48)
- Centers map on user location if available (FR49)
- Updates user location marker as user moves
- Shows relevant area with stores if user location unavailable (FR49)

**And** user location marker is clearly distinguishable from store markers
**And** map smoothly animates when centering on location

**Prerequisites:** Story 7.3 (Store Information)

**Technical Notes:**
- Use `myLocationEnabled: true` on `GoogleMap` widget
- Use `CameraPosition` to center map on user location
- Handle location unavailable scenario gracefully
- Reference: Architecture document "Map & Location Visualization"

---

## Epic 8: Favorites & Saved Content

**Goal:** Allow users to save campaigns for later reference so they can bookmark campaigns they want to revisit.

**FR Coverage:** FR50-FR53

**Value:** Users can bookmark campaigns they want to revisit

### Story 8.1: Favorites Service & Data Persistence

As a developer,
I want favorites service infrastructure,
So that users can save and retrieve favorite campaigns.

**Acceptance Criteria:**

**Given** the project is set up
**When** I implement favorites service
**Then** the app has:
- `FavoritesService` singleton in `lib/services/favorites_service.dart`
- Methods to save campaign to favorites (FR50)
- Methods to remove campaign from favorites (FR52)
- Methods to get all favorite campaigns (FR51)
- Favorites persisted in SharedPreferences with key `'favorite_campaigns'` (FR53)

**And** favorites persist across app sessions (FR53)
**And** favorites are stored as List<String> of campaign IDs

**Prerequisites:** Story 1.1 (Project Setup), Story 5.1 (Campaign Data Models)

**Technical Notes:**
- Follow singleton pattern for `FavoritesService`
- Use SharedPreferences for persistence
- Store campaign IDs, retrieve full campaign objects from `BrandService`
- Reference: Architecture document "Favorites & Saved Content"

### Story 8.2: Save Campaign to Favorites

As a user,
I want to save campaigns to favorites,
So that I can easily find them later.

**Acceptance Criteria:**

**Given** user views a campaign
**When** they tap "Favorilere Ekle" (Add to Favorites) button
**Then** the app:
- Saves campaign to favorites (FR50)
- Shows confirmation feedback (snackbar: "Kampanya favorilere eklendi")
- Updates favorite button state (shows "Favorilerden Çıkar" if already favorited)
- Persists favorite across app sessions (FR53)

**And** favorite can be added from:
- Campaign detail screen
- Campaign card (long press menu, future)

**Prerequisites:** Story 8.1 (Favorites Service), Story 5.4 (Campaign Detail Screen)

**Technical Notes:**
- Implement save method in `FavoritesService`
- Update UI state in `FavoritesProvider`
- Show snackbar confirmation using Material Design 3 `Snackbar`
- UX Reference: UX Design Specification section 7.1 "Feedback Patterns"

### Story 8.3: Favorites Screen & Display

As a user,
I want to view my saved favorite campaigns,
So that I can access them easily.

**Acceptance Criteria:**

**Given** user has saved favorite campaigns
**When** they view favorites screen
**Then** the app displays:
- List of favorite campaigns (FR51)
- Each favorite shows:
  - Campaign card with full details
  - Brand name
  - Campaign title
  - Discount information
  - Expiration date
- Empty state if no favorites: "Henüz favori kampanya yok" with CTA to browse campaigns
- Smooth scrolling performance

**And** favorites are sorted by date added (newest first) or expiration date
**And** expired campaigns are shown but marked as expired

**Prerequisites:** Story 8.2 (Save to Favorites)

**Technical Notes:**
- Create `FavoritesScreen` widget
- Use `FavoritesProvider` to load favorites
- Display campaign cards similar to home screen
- Handle empty state gracefully
- UX Reference: UX Design Specification section 5.3 "Product Favorites Flow"

### Story 8.4: Remove Campaign from Favorites

As a user,
I want to remove campaigns from favorites,
So that I can manage my saved content.

**Acceptance Criteria:**

**Given** user has favorite campaigns
**When** they want to remove a favorite
**Then** the app:
- Provides remove action (swipe to delete or remove button) (FR52)
- Removes campaign from favorites (FR52)
- Shows confirmation feedback (snackbar with undo option)
- Updates favorites list immediately
- Persists removal across app sessions (FR53)

**And** removal can be done from:
- Favorites screen (swipe or button)
- Campaign detail screen (if favorited)

**Prerequisites:** Story 8.3 (Favorites Screen)

**Technical Notes:**
- Implement remove method in `FavoritesService`
- Use `Dismissible` widget for swipe-to-delete
- Show undo snackbar (5 second window)
- Update `FavoritesProvider` state
- UX Reference: UX Design Specification section 7.1 "Empty State Patterns"

---

## Epic 9: User Profile & Preferences

**Goal:** Provide user profile management and language preferences so users can manage account and preferences.

**FR Coverage:** FR1-FR5, FR54-FR57

**Value:** Users can manage account and preferences

### Story 9.1: Guest Mode Support

As a user,
I want to use the app without creating an account,
So that I can try the app without commitment.

**Acceptance Criteria:**

**Given** a user launches the app
**When** they choose not to create an account
**Then** the app:
- Allows full app usage without account (FR1)
- Stores preferences locally (selected brands, favorites)
- Functions normally in guest mode
- Provides option to create account later

**And** guest mode is the default if user skips account creation
**And** guest preferences are stored locally only (no sync)

**Prerequisites:** Story 2.6 (Onboarding Completion)

**Technical Notes:**
- Implement guest mode state in `AuthService`
- Store guest preferences in SharedPreferences
- No authentication required for core features
- Reference: Architecture document "Authentication" - Guest mode supported

### Story 9.2: Optional Account Creation & Authentication

As a user,
I want to optionally create an account,
So that I can sync preferences across devices.

**Acceptance Criteria:**

**Given** a user wants to create an account
**When** they choose to sign up
**Then** the app:
- Provides account creation with email or Google Sign-In (FR2)
- Handles email/password registration
- Handles Google Sign-In authentication
- Creates user account in Firebase Auth
- Stores user session securely

**And** account creation is optional (not required)
**And** user can continue as guest if they skip

**Prerequisites:** Story 9.1 (Guest Mode)

**Technical Notes:**
- Implement `AuthService` with Firebase Auth
- Use `firebase_auth` package for authentication
- Handle Google Sign-In with `google_sign_in` package
- Store auth tokens securely
- Reference: Architecture document "Authentication" and FIREBASE_SETUP.md

### Story 9.3: User Login & Session Management

As a user,
I want to log in and maintain my session,
So that I don't have to log in every time I open the app.

**Acceptance Criteria:**

**Given** a user has an account
**When** they log in
**Then** the app:
- Authenticates user credentials (FR3)
- Maintains session across app restarts (FR3)
- Stores session token securely
- Restores user session on app launch
- Handles session expiration gracefully

**And** user stays logged in until they explicitly log out
**And** session persists across app restarts (FR3)

**Prerequisites:** Story 9.2 (Account Creation)

**Technical Notes:**
- Implement session management in `AuthService`
- Use Firebase Auth session persistence
- Check auth state on app startup
- Handle token refresh automatically
- Reference: Architecture document "Authentication Security"

### Story 9.4: User Logout

As a user,
I want to log out of my account,
So that I can switch accounts or use guest mode.

**Acceptance Criteria:**

**Given** a user is logged in
**When** they choose to log out
**Then** the app:
- Logs out user from account (FR4)
- Clears session tokens
- Returns to guest mode
- Preserves local preferences (or clears based on user choice)
- Shows confirmation dialog before logout

**And** logout is available from profile screen
**And** user can log back in after logout

**Prerequisites:** Story 9.3 (User Login)

**Technical Notes:**
- Implement logout method in `AuthService`
- Clear Firebase Auth session
- Update `AuthProvider` state
- Handle logout confirmation dialog
- UX Reference: UX Design Specification section 7.1 "Confirmation Patterns"

### Story 9.5: Cross-Device Preference Sync

As a user,
I want my preferences to sync across devices,
So that I have consistent experience on all my devices.

**Acceptance Criteria:**

**Given** a user is logged in
**When** they use app on multiple devices
**Then** the app:
- Syncs selected brands across devices (FR5)
- Syncs favorites across devices (future)
- Syncs language preference across devices
- Updates preferences when changed on any device

**And** sync happens automatically when online
**And** local changes are uploaded to cloud
**And** cloud changes are downloaded to device

**Prerequisites:** Story 9.3 (User Login)

**Technical Notes:**
- Implement cloud sync in `AuthService` (future Firebase integration)
- Store user preferences in Firebase Firestore or Realtime Database
- Sync on app startup and when preferences change
- Handle sync conflicts (last write wins or merge strategy)
- Reference: Architecture document "Future API Structure" - User preferences sync

### Story 9.6: Profile Screen & User Information Display

As a user,
I want to view my profile information,
So that I can see my account details.

**Acceptance Criteria:**

**Given** a user is using the app
**When** they view profile screen
**Then** the app displays:
- User profile information (FR54):
  - Name (if provided)
  - Email (if logged in)
  - Account type (Guest/Logged In)
- Language selection option (FR55)
- Account management options:
  - Create account (if guest)
  - Log out (if logged in)
  - Login (if guest)

**And** profile screen is accessible from bottom navigation
**And** profile information is editable (future enhancement)

**Prerequisites:** Story 9.4 (User Logout)

**Technical Notes:**
- Create `ProfileScreen` widget
- Display user info from `AuthProvider`
- Link to language selection
- Show account status
- UX Reference: UX Design Specification section 5.6 "Managing Preferences"

### Story 9.7: Language Preference Management

As a user,
I want to change my language preference,
So that the app displays content in my preferred language.

**Acceptance Criteria:**

**Given** a user views profile screen
**When** they change language preference
**Then** the app:
- Allows language selection (Turkish/English) (FR55)
- Saves language preference to SharedPreferences (FR56)
- Immediately updates app content to selected language (FR57)
- Persists language across app sessions (FR56)

**And** language change applies to:
- All UI text
- Campaign descriptions
- Error messages
- Notifications

**Prerequisites:** Story 9.6 (Profile Screen), Story 2.2 (Language Selection)

**Technical Notes:**
- Reuse language selection from onboarding
- Update app-wide localization on language change
- Store language in SharedPreferences
- Reload app content when language changes
- Reference: Architecture document "Internationalization"

---

## Epic 10: Error Handling & Edge Cases

**Goal:** Handle all error scenarios, empty states, and edge cases gracefully so the app provides robust, user-friendly experience in all scenarios.

**FR Coverage:** FR70-FR75

**Value:** App provides robust, user-friendly experience in all scenarios

### Story 10.1: Network Error Handling & Retry Mechanisms

As a user,
I want clear error messages when network operations fail,
So that I understand what went wrong and can retry.

**Acceptance Criteria:**

**Given** app performs network operation
**When** network error occurs
**Then** the app:
- Displays user-friendly error message (FR70)
- Shows retry button/mechanism (FR73)
- Handles error gracefully without crashing
- Provides context about what failed

**And** error messages are:
- Clear and actionable
- Translated to user's language
- Non-technical (user-friendly)

**And** retry mechanism:
- Allows user to retry failed operation (FR73)
- Shows loading state during retry
- Handles multiple retry attempts

**Prerequisites:** Story 5.6 (Campaign Data Caching)

**Technical Notes:**
- Implement error handling in all service methods
- Display errors via `Snackbar` or error widgets
- Provide retry callbacks in UI
- Use try-catch blocks in async operations
- UX Reference: UX Design Specification section 7.1 "Error" feedback pattern

### Story 10.2: Loading States & Progress Indicators

As a user,
I want to see loading indicators during data operations,
So that I know the app is working.

**Acceptance Criteria:**

**Given** app performs async operation
**When** data is loading
**Then** the app:
- Displays loading state (FR71)
- Shows progress indicator (CircularProgressIndicator or skeleton loader)
- Indicates what is loading (e.g., "Kampanyalar yükleniyor")
- Prevents duplicate requests while loading

**And** loading states are shown for:
- Brand list loading
- Campaign list loading
- Location detection
- Data sync operations

**And** loading indicators are:
- Non-blocking (user can still navigate)
- Clear and visible
- Dismissed when operation completes

**Prerequisites:** Story 10.1 (Network Error Handling)

**Technical Notes:**
- Implement loading state in all providers (`_isLoading` flag)
- Use `CircularProgressIndicator` for actions
- Use skeleton loaders for content lists
- Update loading state in `notifyListeners()`
- UX Reference: UX Design Specification section 7.1 "Loading" pattern

### Story 10.3: Empty State Handling

As a user,
I want to see helpful messages when there's no content,
So that I understand what to do next.

**Acceptance Criteria:**

**Given** app displays content list
**When** no content is available
**Then** the app displays appropriate empty state (FR74):
- No brands: "Marka bulunamadı" with explanation
- No campaigns: "Yakınında kampanya yok" with suggestion to check later (FR34)
- No selected brands: "Henüz marka seçmediniz" with CTA to select brands (FR35)
- No favorites: "Henüz favori kampanya yok" with CTA to browse campaigns

**And** empty states include:
- Clear message explaining situation
- Helpful suggestion or CTA
- Friendly icon/illustration

**Prerequisites:** Story 10.2 (Loading States)

**Technical Notes:**
- Create reusable `EmptyStateWidget`
- Check content availability in providers
- Display appropriate empty state per screen
- Include CTAs to guide user action
- UX Reference: UX Design Specification section 7.1 "Empty State Patterns"

### Story 10.4: Location Unavailable Scenarios

As a user,
I want clear guidance when location is unavailable,
So that I understand how to enable location services.

**Acceptance Criteria:**

**Given** app needs location services
**When** location is unavailable
**Then** the app:
- Handles location unavailable scenarios gracefully (FR75)
- Displays informative message explaining situation
- Provides guidance to enable location:
  - If permission denied: Link to device settings
  - If location services disabled: Instructions to enable
  - If GPS unavailable: Explanation and retry option

**And** app continues to function with degraded experience (no location features)
**And** location-dependent features are disabled or show appropriate messages

**Prerequisites:** Story 4.7 (Location Permission Denial), Story 10.3 (Empty States)

**Technical Notes:**
- Check location service availability in `LocationService`
- Handle `LocationServiceDisabledException`
- Display informative banners/dialogs
- Provide settings navigation
- UX Reference: UX Design Specification "Error States" - Location denied

### Story 10.5: Comprehensive Error Handling & Edge Cases

As a user,
I want the app to handle all edge cases gracefully,
So that I never encounter unexpected crashes or errors.

**Acceptance Criteria:**

**Given** app encounters edge cases
**When** unexpected scenarios occur
**Then** the app:
- Handles all edge cases without crashing
- Displays appropriate error messages
- Provides recovery options when possible
- Logs errors for debugging (debugPrint)

**And** edge cases handled include:
- Invalid data formats
- Missing required fields
- Concurrent operations
- App backgrounding during operations
- Memory constraints
- Battery optimization restrictions

**Prerequisites:** Story 10.4 (Location Unavailable)

**Technical Notes:**
- Add comprehensive error handling in all service methods
- Use try-catch blocks for all async operations
- Validate data before processing
- Handle null/empty data gracefully
- Test edge cases during development
- Reference: Architecture document "Error Handling Pattern"

---

## FR Coverage Matrix

**FR1:** Guest mode → Epic 9, Story 9.1
**FR2:** Account creation → Epic 9, Story 9.2
**FR3:** Login & session → Epic 9, Story 9.3
**FR4:** Logout → Epic 9, Story 9.4
**FR5:** Cross-device sync → Epic 9, Story 9.5
**FR6:** Browse brands → Epic 3, Story 3.2
**FR7:** Search brands → Epic 3, Story 3.3
**FR8:** Filter by category → Epic 3, Story 3.3
**FR9:** Select brands → Epic 3, Story 3.4
**FR10:** Deselect brands → Epic 3, Story 3.4
**FR11:** Visual indication → Epic 3, Story 3.4
**FR12:** Selected count → Epic 3, Story 3.4
**FR13:** Persist selections → Epic 3, Story 3.4
**FR14:** Home screen display → Epic 3, Story 3.5
**FR15:** Multiple entry points → Epic 3, Story 3.6
**FR16:** Foreground location permission → Epic 4, Story 4.1
**FR17:** Background location permission → Epic 4, Story 4.1
**FR18:** Detect current location → Epic 4, Story 4.2
**FR19:** Background monitoring → Epic 4, Story 4.3
**FR20:** Geofence trigger → Epic 4, Story 4.4
**FR21:** Prevent duplicates → Epic 4, Story 4.5
**FR22:** Reset visit status → Epic 4, Story 4.5
**FR23:** Update monitoring → Epic 4, Story 4.6
**FR24:** Handle denial → Epic 4, Story 4.7
**FR25:** Handle disabled → Epic 4, Story 4.7
**FR26:** Display campaigns → Epic 5, Story 5.2
**FR27:** Filter campaigns → Epic 5, Story 5.2
**FR28:** Campaign details → Epic 5, Story 5.3
**FR29:** Exclusive indicators → Epic 5, Story 5.3
**FR30:** Expiration dates → Epic 5, Story 5.3
**FR31:** Filter expired → Epic 5, Story 5.5
**FR32:** View details → Epic 5, Story 5.4
**FR33:** Detail screen → Epic 5, Story 5.4
**FR34:** No campaigns state → Epic 5, Story 5.2
**FR35:** No brands state → Epic 5, Story 5.2
**FR36:** Notification permission → Epic 6, Story 6.1
**FR37:** Campaign notifications → Epic 6, Story 6.2
**FR38:** Notification content → Epic 6, Story 6.2
**FR39:** Discount code in notification → Epic 6, Story 6.2
**FR40:** Exclusive messaging → Epic 6, Story 6.2
**FR41:** General proximity → Epic 6, Story 6.3
**FR42:** Notification tap → Epic 6, Story 6.4
**FR43:** Prevent duplicates → Epic 6, Story 6.5
**FR44:** Handle denial → Epic 6, Story 6.1
**FR45:** Map screen → Epic 7, Story 7.1
**FR46:** Store markers → Epic 7, Story 7.2
**FR47:** Marker tap info → Epic 7, Story 7.3
**FR48:** User location → Epic 7, Story 7.4
**FR49:** Map centering → Epic 7, Story 7.4
**FR50:** Save favorites → Epic 8, Story 8.2
**FR51:** View favorites → Epic 8, Story 8.3
**FR52:** Remove favorites → Epic 8, Story 8.4
**FR53:** Persist favorites → Epic 8, Story 8.1
**FR54:** View profile → Epic 9, Story 9.6
**FR55:** Language selection → Epic 9, Story 9.7
**FR56:** Language persistence → Epic 9, Story 9.7
**FR57:** Display in language → Epic 9, Story 9.7
**FR58:** Introduction screens → Epic 2, Story 2.1
**FR59:** Explain value → Epic 2, Story 2.1
**FR60:** Brand selection guide → Epic 2, Story 2.5
**FR61:** Location permission onboarding → Epic 2, Story 2.3
**FR62:** Notification permission onboarding → Epic 2, Story 2.4
**FR63:** Track completion → Epic 2, Story 2.6
**FR64:** Skip onboarding → Epic 2, Story 2.1
**FR65:** Cache brand data → Epic 5, Story 5.6
**FR66:** Cache campaign data → Epic 5, Story 5.6
**FR67:** Offline functionality → Epic 5, Story 5.6
**FR68:** Sync when online → Epic 5, Story 5.6
**FR69:** Persist brands → Epic 3, Story 3.1
**FR70:** Network error handling → Epic 10, Story 10.1
**FR71:** Loading states → Epic 10, Story 10.2
**FR72:** Error messages → Epic 10, Story 10.1
**FR73:** Retry mechanisms → Epic 10, Story 10.1
**FR74:** Empty states → Epic 10, Story 10.3
**FR75:** Location unavailable → Epic 10, Story 10.4

**Validation:** All 75 FRs are covered by at least one story.

---

## Summary

**Total Epics:** 10
**Total Stories:** 58

**Epic Breakdown:**
- **Epic 1:** Foundation & Project Setup (1 story)
- **Epic 2:** User Onboarding & First Experience (6 stories)
- **Epic 3:** Brand Selection & Management (6 stories)
- **Epic 4:** Location Services & Geofencing (7 stories)
- **Epic 5:** Campaign Discovery & Display (6 stories)
- **Epic 6:** Notification System (5 stories)
- **Epic 7:** Map Visualization (4 stories)
- **Epic 8:** Favorites & Saved Content (4 stories)
- **Epic 9:** User Profile & Preferences (7 stories)
- **Epic 10:** Error Handling & Edge Cases (5 stories)

**Context Incorporated:**
- ✅ PRD requirements (75 functional requirements)
- ✅ UX interaction patterns and component specifications
- ✅ Architecture technical decisions and implementation patterns

**Status:** COMPLETE - Ready for Phase 4 Implementation!

**Next Steps:**
- Use `create-story` workflow to generate individual story implementation plans
- Begin implementation with Epic 1 (Foundation) and proceed sequentially
- Each story is sized for single dev agent session completion
- Stories include detailed acceptance criteria with BDD format
- Technical notes reference Architecture and UX Design documents

---

_For implementation: Use the `create-story` workflow to generate individual story implementation plans from this epic breakdown._

_This document incorporates context from PRD, UX Design Specification, and Architecture documents. All 75 functional requirements are mapped to stories with detailed acceptance criteria._


