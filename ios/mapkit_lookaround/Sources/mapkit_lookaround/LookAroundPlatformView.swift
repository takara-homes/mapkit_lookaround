import Flutter
import UIKit
import SwiftUI
import MapKit

class LookAroundPlatformView: NSObject, FlutterPlatformView {
    private var _view: UIView
    private var channel: FlutterMethodChannel
    private var latitude: Double = 0.0
    private var longitude: Double = 0.0
    private var allowsNavigation: Bool = false
    private var badgePosition: Int = 0

    init(
        frame: CGRect,
        viewIdentifier viewId: Int64,
        arguments args: Any?,
        binaryMessenger messenger: FlutterBinaryMessenger?
    ) {
        _view = UIView()
        channel = FlutterMethodChannel(name: "com.example/mapkit_lookaround_preview_\(viewId)", binaryMessenger: messenger!)
        
        if let dict = args as? [String: Any] {
            self.latitude = dict["latitude"] as? Double ?? 0.0
            self.longitude = dict["longitude"] as? Double ?? 0.0
            self.allowsNavigation = dict["allowsNavigation"] as? Bool ?? false
            self.badgePosition = dict["badgePosition"] as? Int ?? 0
        }
        
        super.init()
        
        // Check iOS version before creating SwiftUI view
        if #available(iOS 16.0, *) {
            let lookAroundSwiftUIView = LookAroundSwiftUIView(channel: channel, args: args)
            let hostingController = UIHostingController(rootView: lookAroundSwiftUIView)
            hostingController.view.frame = _view.bounds
            hostingController.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            _view.addSubview(hostingController.view)
        }
        // iOS 15: Don't show anything - widget will be invisible
        
        channel.setMethodCallHandler({
            [weak self] (call: FlutterMethodCall, result: @escaping FlutterResult) -> Void in
            self?.handle(call, result: result)
        })
    }

    func view() -> UIView {
        return _view
    }

    func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        if call.method == "presentFullScreen" {
            if #available(iOS 17.0, *) {
                presentFullScreenIOS17(result: result)
            } else {
                result(FlutterError(
                    code: "UNSUPPORTED_IOS_VERSION",
                    message: "Look Around requires iOS 17 or later",
                    details: nil
                ))
            }
        } else {
            result(FlutterMethodNotImplemented)
        }
    }
    
    @available(iOS 17.0, *)
    private func presentFullScreenIOS17(result: @escaping FlutterResult) {
        let coordinate = CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
        let request = MKLookAroundSceneRequest(coordinate: coordinate)
        request.getSceneWithCompletionHandler { (scene, error) in
            if let scene = scene {
                let lookAroundViewController = MKLookAroundViewController(scene: scene)
                lookAroundViewController.isNavigationEnabled = self.allowsNavigation
                switch self.badgePosition {
                case 1:
                    lookAroundViewController.badgePosition = .topLeading
                case 2:
                    lookAroundViewController.badgePosition = .topTrailing
                default:
                    lookAroundViewController.badgePosition = .bottomTrailing
                }
                if let rootViewController = UIApplication.shared.windows.first?.rootViewController {
                    rootViewController.present(lookAroundViewController, animated: true, completion: nil)
                }
            }
        }
        result(nil)
    }
}
