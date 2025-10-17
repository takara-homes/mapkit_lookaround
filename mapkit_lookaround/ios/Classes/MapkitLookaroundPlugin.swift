import Flutter
import UIKit

public class MapkitLookaroundPlugin: NSObject, FlutterPlugin {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let factory = LookAroundPlatformViewFactory(messenger: registrar.messenger())
    registrar.register(factory, withId: "com.example/mapkit_lookaround_preview")
  }
}
