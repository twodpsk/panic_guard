import Flutter
import UIKit
import GoogleMaps   // ⭐ 추가 필요!

@main
@objc class AppDelegate: FlutterAppDelegate {
    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {

        // ⭐ Google Maps API Key 등록
        GMSServices.provideAPIKey("AIzaSyDdb3Iyom_7wpmkJkyRckaI6fzuEn-uh0A")

        GeneratedPluginRegistrant.register(with: self)
        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }
}
