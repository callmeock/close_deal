import 'package:flutter/material.dart';

/// Error Handler Utility (Story 10.1)
/// 
/// Provides user-friendly error messages (FR70) - Story 10.1
/// Handles network errors gracefully (Story 10.1)
/// Displays error messages to users (Story 10.1)
class ErrorHandler {
  /// Get user-friendly error message (Story 10.1)
  /// 
  /// Displays user-friendly error message (FR70) - Story 10.1
  /// Error messages are clear and actionable (Story 10.1)
  /// Error messages are non-technical (user-friendly) (Story 10.1)
  static String getUserFriendlyMessage(dynamic error) {
    if (error == null) {
      return 'Bir hata oluştu. Lütfen tekrar deneyin.';
    }

    final errorString = error.toString().toLowerCase();

    // Network errors
    if (errorString.contains('socketexception') ||
        errorString.contains('network') ||
        errorString.contains('connection') ||
        errorString.contains('internet')) {
      return 'İnternet bağlantınızı kontrol edin ve tekrar deneyin.';
    }

    // Timeout errors
    if (errorString.contains('timeout') ||
        errorString.contains('timed out')) {
      return 'İşlem zaman aşımına uğradı. Lütfen tekrar deneyin.';
    }

    // Server errors
    if (errorString.contains('500') ||
        errorString.contains('server error') ||
        errorString.contains('internal error')) {
      return 'Sunucu hatası oluştu. Lütfen daha sonra tekrar deneyin.';
    }

    // Not found errors
    if (errorString.contains('404') ||
        errorString.contains('not found')) {
      return 'İstenen içerik bulunamadı.';
    }

    // Unauthorized errors
    if (errorString.contains('401') ||
        errorString.contains('unauthorized') ||
        errorString.contains('unauthenticated')) {
      return 'Oturumunuz sona ermiş. Lütfen tekrar giriş yapın.';
    }

    // Forbidden errors
    if (errorString.contains('403') ||
        errorString.contains('forbidden')) {
      return 'Bu işlem için yetkiniz bulunmamaktadır.';
    }

    // Location errors (Story 10.4)
    if (errorString.contains('location') ||
        errorString.contains('gps') ||
        errorString.contains('geolocator')) {
      return 'Konum bilgisi alınamadı. Lütfen konum servislerini kontrol edin.';
    }

    // JSON/Data format errors (Story 10.5)
    if (errorString.contains('json') ||
        errorString.contains('format') ||
        errorString.contains('parse') ||
        errorString.contains('formatexception')) {
      return 'Veri formatı geçersiz. Lütfen tekrar deneyin.';
    }

    // Type cast errors (Story 10.5)
    if (errorString.contains('type') ||
        errorString.contains('cast') ||
        errorString.contains('invalid')) {
      return 'Veri tipi hatası oluştu. Lütfen tekrar deneyin.';
    }

    // Missing field errors (Story 10.5)
    if (errorString.contains('missing') ||
        errorString.contains('required') ||
        errorString.contains('null')) {
      return 'Gerekli bilgiler eksik. Lütfen tekrar deneyin.';
    }

    // Default error message
    return 'Bir hata oluştu. Lütfen tekrar deneyin.';
  }

  /// Log error for debugging (Story 10.5)
  /// 
  /// Logs errors for debugging (debugPrint) - Story 10.5
  /// Provides context about what failed (Story 10.5)
  static void logError(dynamic error, {String? context, StackTrace? stackTrace}) {
    final contextStr = context != null ? '[$context] ' : '';
    debugPrint('ERROR $contextStr${error.toString()}');
    if (stackTrace != null) {
      debugPrint('STACK TRACE: $stackTrace');
    }
  }

  /// Get location unavailable message (Story 10.4)
  /// 
  /// Handles location unavailable scenarios gracefully (FR75) - Story 10.4
  /// Displays informative message explaining situation (Story 10.4)
  static String getLocationUnavailableMessage({
    bool? isPermissionDenied,
    bool? isServiceDisabled,
    bool? isGpsUnavailable,
  }) {
    if (isServiceDisabled == true) {
      return 'Konum servisleri kapalı. Lütfen ayarlardan açın.';
    }
    
    if (isPermissionDenied == true) {
      return 'Konum izni reddedildi. Yakındaki kampanyaları görmek için izin gereklidir.';
    }
    
    if (isGpsUnavailable == true) {
      return 'GPS sinyali alınamadı. Lütfen açık alana çıkın ve tekrar deneyin.';
    }
    
    return 'Konum bilgisi alınamadı. Lütfen konum servislerini kontrol edin.';
  }

  /// Show error snackbar (Story 10.1)
  /// 
  /// Displays user-friendly error message (FR70) - Story 10.1
  /// Error messages are clear and actionable (Story 10.1)
  static void showErrorSnackBar(BuildContext context, dynamic error, {VoidCallback? onRetry}) {
    final message = getUserFriendlyMessage(error);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 4),
        action: onRetry != null
            ? SnackBarAction(
                label: 'Tekrar Dene',
                textColor: Colors.white,
                onPressed: onRetry,
              )
            : null,
      ),
    );
  }

  /// Show error dialog with retry option (Story 10.1)
  /// 
  /// Shows retry button/mechanism (FR73) - Story 10.1
  /// Allows user to retry failed operation (FR73) - Story 10.1
  static Future<bool?> showErrorDialog(
    BuildContext context,
    dynamic error, {
    String? title,
    VoidCallback? onRetry,
  }) {
    final message = getUserFriendlyMessage(error);
    
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.red),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title ?? 'Hata',
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('İptal'),
          ),
          if (onRetry != null)
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(true);
                onRetry();
              },
              child: const Text('Tekrar Dene'),
            ),
        ],
      ),
    );
  }
}

