import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../models/campaign.dart';
import '../models/brand.dart';

/// Notification Service Foundation (Story 6.1)
/// 
/// Manages local notifications with:
/// - Notification permission requests (FR36)
/// - Campaign notifications (FR37-FR40)
/// - Store proximity notifications (FR41)
/// - Notification tap handling and deep linking (FR42)
/// - Graceful permission denial handling (FR44)
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  bool? _permissionGranted;
  
  // Notification tap callback (Story 6.1, 6.4)
  Function(String? payload)? onNotificationTapped;
  
  // Expose notifications plugin for app launch details (Story 6.4)
  FlutterLocalNotificationsPlugin get notificationsPlugin => _notifications;

  /// Request notification permission (FR36) - Story 6.1
  /// 
  /// Permission rationale: "To alert you about active campaigns when you're near stores"
  /// Returns true if permission is granted, false otherwise
  /// Handles permission denial gracefully (FR44)
  Future<bool> requestPermission() async {
    await initialize();
    
    // Android
    final androidPlugin = _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    
    if (androidPlugin != null) {
      // Android - request notification permission
      // Permission rationale: "To alert you about active campaigns when you're near stores" (Story 6.1)
      final granted = await androidPlugin.requestNotificationsPermission();
      _permissionGranted = granted ?? false;
      return _permissionGranted!;
    }
    
    // iOS
    final iosPlugin = _notifications.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    
    if (iosPlugin != null) {
      // iOS - request notification permission
      // Permission rationale: "To alert you about active campaigns when you're near stores" (Story 6.1)
      final settings = await iosPlugin.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      _permissionGranted = settings ?? false;
      return _permissionGranted!;
    }
    
    // Permission denied - handled gracefully (FR44) - Story 6.1
    _permissionGranted = false;
    return false;
  }

  /// Check if notification permission is granted
  Future<bool> isPermissionGranted() async {
    if (_permissionGranted != null) {
      return _permissionGranted!;
    }
    
    await initialize();
    
    // Android
    final androidPlugin = _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    
    if (androidPlugin != null) {
      final granted = await androidPlugin.areNotificationsEnabled();
      _permissionGranted = granted ?? false;
      return _permissionGranted!;
    }
    
    // iOS
    final iosPlugin = _notifications.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    
    if (iosPlugin != null) {
      final settings = await iosPlugin.checkPermissions();
      _permissionGranted = settings?.isEnabled ?? false;
      return _permissionGranted!;
    }
    
    return false;
  }

  /// Initialize notification service (Story 6.1)
  /// 
  /// Sets up notification channels for Android:
  /// - Campaign notifications channel (high priority)
  /// - Proximity notifications channel (default priority)
  /// 
  /// Does NOT request permissions - permissions should be requested on permission screens
  Future<void> initialize() async {
    if (_initialized) return;

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    // Don't request permissions during initialization - request them on permission screens
    // Permissions will be requested via requestPermission() method when user taps "İzin Ver"
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Android notification channels (Story 6.1)
    // Campaign notifications channel - high priority
    const campaignChannel = AndroidNotificationChannel(
      'campaigns_channel',
      'Kampanya Bildirimleri',
      description: 'Yakındaki mağaza kampanyalarından bildirimler',
      importance: Importance.high,
      playSound: true,
      enableVibration: true,
    );

    // Proximity notifications channel - default priority (Story 6.1)
    const proximityChannel = AndroidNotificationChannel(
      'proximity_channel',
      'Yakınlık Bildirimleri',
      description: 'Yakındaki mağaza bildirimleri',
      importance: Importance.defaultImportance,
      playSound: true,
      enableVibration: false,
    );

    final androidPlugin = _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    
    if (androidPlugin != null) {
      await androidPlugin.createNotificationChannel(campaignChannel);
      await androidPlugin.createNotificationChannel(proximityChannel);
    }

    _initialized = true;
  }

  /// Handle notification tap (Story 6.1)
  /// 
  /// Notification includes tap action to open app (FR42)
  /// Payload contains campaign ID or store ID for deep linking
  void _onNotificationTapped(NotificationResponse response) {
    debugPrint('Notification tapped: ${response.payload}');
    
    // Call callback for deep linking (Story 6.1)
    // Notification includes tap action to open app (FR42)
    if (onNotificationTapped != null) {
      onNotificationTapped!(response.payload);
    }
  }

  /// Show campaign notification (Story 6.2)
  /// 
  /// Sends notification with campaign information (FR37)
  /// Notification displays:
  /// - Brand name (FR38)
  /// - Store name (FR38)
  /// - Campaign title (FR38)
  /// - Discount information (FR38)
  /// - Discount code (if available) (FR39)
  /// Notification distinguishes exclusive campaigns (FR40)
  /// Notification includes tap action to open app (FR42)
  /// 
  /// Notification appears immediately when geofence triggered
  /// Notification is not sent if already sent (handled by cooldown in LocationService)
  Future<void> showCampaignNotification(
    Campaign campaign,
    Brand brand,
    Store store,
  ) async {
    await initialize();
    
    // Check if notification permission is granted (Story 6.2)
    final hasPermission = await isPermissionGranted();
    if (!hasPermission) {
      debugPrint('Notification permission not granted, skipping notification');
      return;
    }

    const androidDetails = AndroidNotificationDetails(
      'campaigns_channel',
      'Kampanya Bildirimleri',
      channelDescription: 'Yakındaki mağaza kampanyalarından bildirimler',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      styleInformation: BigTextStyleInformation(''),
      // Notification includes tap action to open app (FR42) - Story 6.2
      enableVibration: true,
      playSound: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    // Notification displays brand name and store name (FR38) - Story 6.2
    // Notification distinguishes exclusive campaigns with special messaging (FR40)
    String title = campaign.isExclusive
        ? '🎯 Özel İndirim: ${brand.name}' // Exclusive campaign special messaging (FR40)
        : '🏪 ${brand.name} - ${store.name}'; // Brand name and store name (FR38)
    
    // Notification displays campaign title and discount information (FR38) - Story 6.2
    String body = campaign.title; // Campaign title (FR38)
    
    // Discount information (FR38) - Story 6.2
    if (campaign.discountPercentage != null) {
      body += '\n%${campaign.discountPercentage!.toInt()} İndirim!';
    }
    
    // Discount code (if available) (FR39) - Story 6.2
    if (campaign.discountCode != null) {
      body += '\nKod: ${campaign.discountCode}';
    }

    // Sends notification with campaign information (FR37) - Story 6.2
    // Payload contains campaign ID for deep linking (FR42)
    await _notifications.show(
      campaign.id.hashCode,
      title,
      body,
      details,
      payload: campaign.id, // Notification includes tap action to open app (FR42)
    );
    
    debugPrint('Campaign notification sent: ${campaign.title} at ${store.name}');
  }

  /// Show general store proximity notification (Story 6.3)
  /// 
  /// Sends general store proximity notification (FR41)
  /// Notification displays:
  /// - Brand name
  /// - Store name
  /// - "Yakındasınız" (You're nearby) message
  /// Notification includes tap action to open app
  /// 
  /// Notification follows same cooldown rules as campaign notifications
  /// Notification is less prominent than campaign notifications (lower priority channel)
  Future<void> showStoreNearbyNotification(Store store, Brand brand) async {
    await initialize();
    
    // Check if notification permission is granted (Story 6.3)
    final hasPermission = await isPermissionGranted();
    if (!hasPermission) {
      debugPrint('Notification permission not granted, skipping notification');
      return;
    }

    // Use proximity channel with lower priority (Story 6.3)
    // Notification is less prominent than campaign notifications
    const androidDetails = AndroidNotificationDetails(
      'proximity_channel', // Different channel for general notifications (Story 6.3)
      'Yakınlık Bildirimleri',
      channelDescription: 'Yakındaki mağaza bildirimleri',
      importance: Importance.defaultImportance, // Lower priority than campaign notifications
      priority: Priority.defaultPriority, // Less prominent than campaign notifications
      icon: '@mipmap/ic_launcher',
      enableVibration: false, // Less prominent - no vibration
      playSound: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    // Notification displays brand name and store name (Story 6.3)
    // "Yakındasınız" (You're nearby) message (FR41)
    final title = '📍 ${brand.name} yakınındasınız!'; // Brand name
    final body = '${store.name} mağazasının yakınındasınız'; // Store name and "Yakındasınız" message

    // Sends general store proximity notification (FR41) - Story 6.3
    // Notification includes tap action to open app (payload contains store ID)
    await _notifications.show(
      store.id.hashCode,
      title,
      body,
      details,
      payload: store.id, // Notification includes tap action to open app
    );
    
    debugPrint('Store proximity notification sent: ${store.name} (${brand.name})');
  }

  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }
}

