import UIKit
import Flutter
import StoreKit  // Import StoreKit to use the payment queue for the redemption sheet

@main
@objc class AppDelegate: FlutterAppDelegate {
  
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // FirebaseApp.configure() // Uncomment if you are using Firebase
    GeneratedPluginRegistrant.register(with: self)

    // Create a method channel for environment check
    let controller: FlutterViewController = window?.rootViewController as! FlutterViewController
    let environmentChannel = FlutterMethodChannel(name: "app.environment",
                                                  binaryMessenger: controller.binaryMessenger)

    environmentChannel.setMethodCallHandler { [weak self] (call: FlutterMethodCall, result: @escaping FlutterResult) in
      // Use 'self' explicitly to call instance method
      if call.method == "getEnvironment" {
        result(self?.isSandboxEnvironment() == true ? "sandbox" : "production")
      } else {
        result(FlutterMethodNotImplemented)
      }
    }

    // Create a method channel for opening the redeem code sheet
    let redeemCodeChannel = FlutterMethodChannel(name: "redeemcode.channel/redeem", binaryMessenger: controller.binaryMessenger)
    
    redeemCodeChannel.setMethodCallHandler { (call: FlutterMethodCall, result: @escaping FlutterResult) in
      if call.method == "openRedeemCodeSheet" {
        // Call the SKPaymentQueue method to present the redeem code sheet
        if #available(iOS 14.0, *) {
          SKPaymentQueue.default().presentCodeRedemptionSheet()
          result(nil)  // Return success if the sheet was opened
        } else {
          result(FlutterError(code: "UNAVAILABLE", message: "Code redemption sheet is unavailable on this iOS version", details: nil))
        }
      } else {
        result(FlutterMethodNotImplemented)
      }
    }

    if #available(iOS 10.0, *) {
      UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate
    }

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
  
  func isSandboxEnvironment() -> Bool {
    if let receiptURL = Bundle.main.appStoreReceiptURL {
      return receiptURL.lastPathComponent == "sandboxReceipt"
    }
    return false
  }
}
