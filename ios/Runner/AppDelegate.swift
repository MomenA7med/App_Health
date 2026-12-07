import Flutter
import PushKit
import UIKit
import flutter_callkit_incoming

@main
@objc class AppDelegate: FlutterAppDelegate, PKPushRegistryDelegate {
  private var voipRegistry: PKPushRegistry?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    if #available(iOS 10.0, *) {
      UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate
    }
    // VoIP pushes ring the doctor even when the app is closed.
    let registry = PKPushRegistry(queue: .main)
    registry.delegate = self
    registry.desiredPushTypes = [.voIP]
    voipRegistry = registry
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func pushRegistry(
    _ registry: PKPushRegistry,
    didUpdate pushCredentials: PKPushCredentials,
    for type: PKPushType
  ) {
    let token = pushCredentials.token.map { String(format: "%02x", $0) }.joined()
    SwiftFlutterCallkitIncomingPlugin.sharedInstance?.setDevicePushTokenVoIP(token)
  }

  func pushRegistry(_ registry: PKPushRegistry, didInvalidatePushTokenFor type: PKPushType) {
    SwiftFlutterCallkitIncomingPlugin.sharedInstance?.setDevicePushTokenVoIP("")
  }

  func pushRegistry(
    _ registry: PKPushRegistry,
    didReceiveIncomingPushWith payload: PKPushPayload,
    for type: PKPushType,
    completion: @escaping () -> Void
  ) {
    guard type == .voIP, let plugin = SwiftFlutterCallkitIncomingPlugin.sharedInstance else {
      completion()
      return
    }

    let body = payload.dictionaryPayload
    let callId = body["callId"] as? String ?? ""
    let isValid =
      body["type"] as? String == "IncomingCall"
      && UUID(uuidString: callId) != nil
      && !hasExpired(body["expiresAt"] as? String)

    // iOS terminates an app that receives a VoIP push without showing a call,
    // so an unusable push is shown and ended at once.
    let data = flutter_callkit_incoming.Data(
      id: isValid ? callId : UUID().uuidString,
      nameCaller: body["patientName"] as? String ?? "VIA",
      handle: "VIA",
      type: 1
    )
    data.appName = "VIA"
    data.duration = 60000
    data.extra = ["callId": callId]
    data.supportsDTMF = false
    data.supportsHolding = false
    data.supportsGrouping = false
    data.supportsUngrouping = false

    plugin.showCallkitIncoming(data, fromPushKit: true) {
      if !isValid {
        plugin.endCall(data)
      }
      completion()
    }
  }

  private func hasExpired(_ value: String?) -> Bool {
    guard let value = value else { return false }
    let formatter = ISO8601DateFormatter()
    var date = formatter.date(from: value)
    if date == nil {
      formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
      date = formatter.date(from: value)
    }
    return date.map { $0 < Date() } ?? false
  }
}
