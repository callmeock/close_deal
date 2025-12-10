import Flutter
import UIKit
import GoogleMaps

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Google Maps API Key - YOUR_API_KEY_HERE kısmını kendi API key'inizle değiştirin
    GMSServices.provideAPIKey("AIzaSyAmx9bwWIz_uamRXoJtkTNp2_K6tv-_86M")
    
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
