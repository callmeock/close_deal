import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'providers/brand_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/favorites_provider.dart';
import 'services/location_service.dart';
import 'services/notification_service.dart';
import 'services/brand_service.dart';
import 'services/location_manager.dart';
import 'services/app_preferences.dart';
import 'services/auth_service.dart';
import 'screens/home_screen.dart';
import 'screens/intro_screen.dart';
import 'screens/campaign_detail_screen.dart';
import 'screens/map_screen.dart';
import 'models/brand.dart';

// Global navigator key for deep linking (Story 6.4)
final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

/// Handle notification tap and navigate to appropriate screen (Story 6.4)
/// 
/// Deep linking works correctly:
/// - Campaign notifications → Campaign detail screen with campaign ID
/// - General notifications → Map screen centered on store
/// 
/// Handles notification tap even when app is closed
/// Preserves notification payload data
Future<void> _handleNotificationTap(String? payload) async {
  if (payload == null) return;
  
  // Get BrandService instance for data access
  final brandService = BrandService();
  
  try {
    // Try to find campaign by ID (campaign notification)
    final allCampaigns = await brandService.getAllActiveCampaigns();
    final campaign = allCampaigns.firstWhere(
      (c) => c.id == payload,
      orElse: () => throw Exception('Campaign not found'),
    );
    
    // Campaign notification → Campaign detail screen (FR42) - Story 6.4
    // Opens to campaign detail screen (if campaign notification)
    if (_navigatorKey.currentContext != null) {
      final brands = await brandService.getAllBrands();
      final brand = brands.firstWhere((b) => b.id == campaign.brandId);
      
      Navigator.of(_navigatorKey.currentContext!).push(
        MaterialPageRoute(
          builder: (context) => CampaignDetailScreen(
            campaign: campaign,
            brand: brand,
          ),
        ),
      );
    }
  } catch (e) {
    // If campaign not found, treat as store ID (proximity notification)
    // General notifications → Map screen centered on store - Story 6.4
    // Opens to store/map view (if general proximity notification)
    try {
      final brands = await brandService.getAllBrands();
      Store? targetStore;
      Brand? targetBrand;
      
      for (final brand in brands) {
        try {
          final store = brand.stores.firstWhere(
            (s) => s.id == payload,
          );
          targetStore = store;
          targetBrand = brand;
          break;
        } catch (e) {
          // Continue searching in next brand
          continue;
        }
      }
      
      if (targetStore != null && targetBrand != null && _navigatorKey.currentContext != null) {
        Navigator.of(_navigatorKey.currentContext!).push(
          MaterialPageRoute(
            builder: (context) => MapScreen(
              initialStore: targetStore,
              initialBrand: targetBrand,
            ),
          ),
        );
      }
    } catch (e2) {
      debugPrint('Error handling notification tap: $e2');
    }
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Firebase'i başlat (opsiyonel - Firebase kullanmıyorsanız bu satırı kaldırabilirsiniz)
  try {
    await Firebase.initializeApp();
    
    // AuthService'i Firebase initialize edildikten sonra başlat
    final authService = AuthService();
    await authService.initialize();
  } catch (e) {
    // Firebase yapılandırılmamışsa devam et
    debugPrint('Firebase başlatılamadı: $e');
  }
  
  // Bildirim servisini başlat
  final notificationService = NotificationService();
  await notificationService.initialize();
  
  // Notification tap handling callback (Story 6.4)
  // Handle notification tap for deep linking
  notificationService.onNotificationTapped = (payload) {
    _handleNotificationTap(payload);
  };
  
  // Konum servisini başlat ve callback'leri ayarla (Story 6.2)
  // Wire LocationService.onStoreEntered callback to NotificationService
  final locationService = LocationService();
  final brandService = BrandService();
  
  // Check for notification that launched app (Story 6.4)
  // Handles notification tap even when app is closed
  final notificationDetails = await notificationService.notificationsPlugin.getNotificationAppLaunchDetails();
  if (notificationDetails?.didNotificationLaunchApp ?? false) {
    final payload = notificationDetails!.notificationResponse?.payload;
    if (payload != null) {
      // Handle notification tap that launched app
      // Preserves notification payload data
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _handleNotificationTap(payload);
      });
    }
  }
  
  locationService.onStoreEntered = (store) async {
    // Campaign Notification Triggering (Story 6.2)
    // Given user enters store geofence with active campaigns
    // When geofence is triggered
    // Then the app sends notification with campaign information (FR37)
    
    // Mağaza yakınına girildiğinde kampanyaları kontrol et
    final campaigns = await brandService.getCampaignsForStore(store.id);
    final brands = await brandService.getAllBrands();
    final brand = brands.firstWhere((b) => b.id == store.brandId);
    
    // Check if store has active campaigns before sending (Story 6.3)
    if (campaigns.isNotEmpty) {
      // Her aktif kampanya için bildirim gönder (Story 6.2)
      // Notification appears immediately when geofence triggered
      for (final campaign in campaigns) {
        await NotificationService().showCampaignNotification(
          campaign,
          brand,
          store,
        );
      }
    } else {
      // General Store Proximity Notifications (Story 6.3)
      // Given user enters store geofence without active campaigns
      // When geofence is triggered
      // Then the app sends general store proximity notification (FR41)
      // Send general notification if no campaigns available
      await NotificationService().showStoreNearbyNotification(store, brand);
    }
  };
  
  // Location Manager'ı başlat
  await LocationManager().initialize();
  
  // Uygulama yönlendirmesini dikey tut
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _isOnboardingCompleted = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkOnboardingStatus();
  }

  Future<void> _checkOnboardingStatus() async {
    final completed = await AppPreferences().isOnboardingCompleted();
    setState(() {
      _isOnboardingCompleted = completed;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return MaterialApp(
        home: Scaffold(
          body: Center(
            child: CircularProgressIndicator(
              color: Colors.deepPurple,
            ),
          ),
        ),
      );
    }

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => BrandProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => FavoritesProvider()),
      ],
      child: MaterialApp(
        title: 'Close Deal',
        debugShowCheckedModeBanner: false,
        // Notification tap handling & deep linking (Story 6.4)
        navigatorKey: _navigatorKey,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.light(
            primary: const Color(0xFF7B1FA2), // Primary Purple - UX Design Spec
            secondary: const Color(0xFFFF6B35), // Secondary Orange - UX Design Spec
            error: const Color(0xFFE91E63), // Error Pink - UX Design Spec
            surface: const Color(0xFFFAFAFA), // Background Light - UX Design Spec
            onPrimary: Colors.white,
            onSecondary: Colors.white,
            onError: Colors.white,
            onSurface: const Color(0xFF212121), // Text Primary - UX Design Spec
          ),
          cardTheme: CardThemeData(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            color: const Color(0xFFF5F5F5), // Background (Card backgrounds)
          ),
          appBarTheme: const AppBarTheme(
            centerTitle: false,
            elevation: 0,
            backgroundColor: Color(0xFFFAFAFA), // Background Light
            foregroundColor: Color(0xFF212121), // Text Primary
          ),
          scaffoldBackgroundColor: const Color(0xFFFAFAFA), // Background Light
          dividerColor: const Color(0xFFE0E0E0), // Border
        ),
        home: _isOnboardingCompleted ? const HomeScreen() : const IntroScreen(),
      ),
    );
  }
}
