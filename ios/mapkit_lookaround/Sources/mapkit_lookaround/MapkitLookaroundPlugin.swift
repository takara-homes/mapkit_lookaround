import Flutter
import UIKit
import MapKit

public class MapkitLookaroundPlugin: NSObject, FlutterPlugin {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "com.example/mapkit_lookaround", binaryMessenger: registrar.messenger())
    let instance = MapkitLookaroundPlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)

    let factory = LookAroundPlatformViewFactory(messenger: registrar.messenger())
    registrar.register(factory, withId: "com.example/mapkit_lookaround_preview")
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "isLookAroundAvailable":
      // Check iOS version first
      if #available(iOS 16.0, *) {
          guard let args = call.arguments as? [String: Any],
                let latitude = args["latitude"] as? Double,
                let longitude = args["longitude"] as? Double else {
            result(FlutterError(code: "INVALID_ARGUMENTS", message: "Invalid arguments", details: nil))
            return
          }
          let coordinate = CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
          let request = MKLookAroundSceneRequest(coordinate: coordinate)
          request.getSceneWithCompletionHandler { (scene, error) in
              if error != nil {
                  result(false)
              } else if scene != nil {
                  result(true)
              } else {
                  result(false)
              }
          }
      } else {
          // Look Around requires iOS 16+
          result(false)
      }
    default:
      result(FlutterMethodNotImplemented)
    }
  }
}
