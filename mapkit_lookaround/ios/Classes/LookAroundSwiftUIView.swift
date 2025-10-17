import SwiftUI
import MapKit
import Flutter

struct LookAroundSwiftUIView: View {
    let channel: FlutterMethodChannel
    let args: Any?

    @State private var lookAroundScene: MKLookAroundScene?
    @State private var isLoading = false
    @State private var errorMessage: String?

    private var latitude: Double = 0.0
    private var longitude: Double = 0.0
    private var allowsNavigation: Bool = false
    private var badgePosition: Int = 0

    init(channel: FlutterMethodChannel, args: Any?) {
        self.channel = channel
        self.args = args
        
        if let dict = args as? [String: Any] {
            self.latitude = dict["latitude"] as? Double ?? 0.0
            self.longitude = dict["longitude"] as? Double ?? 0.0
            self.allowsNavigation = dict["allowsNavigation"] as? Bool ?? false
            self.badgePosition = dict["badgePosition"] as? Int ?? 0
        }
    }

    var body: some View {
        VStack {
            if isLoading {
                ProgressView("Loading Look Around...")
            } else if let errorMessage = errorMessage {
                Text("Error: \(errorMessage)")
                    .foregroundColor(.red)
            } else if lookAroundScene != nil {
                MapKit.LookAroundPreview(scene: $lookAroundScene)
            } else {
                Text("No Look Around data available for this location.")
                    .padding()
            }
        }
        .onAppear {
            loadLookAroundScene()
        }
        .onReceive(NotificationCenter.default.publisher(for: UIDevice.orientationDidChangeNotification)) { _ in
            // Handle orientation changes if needed
        }
        .onTapGesture {
            channel.invokeMethod("presentFullScreen", arguments: nil)
        }
    }

    private func loadLookAroundScene() {
        isLoading = true
        errorMessage = nil
        lookAroundScene = nil

        let coordinate = CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
        let request = MKLookAroundSceneRequest(coordinate: coordinate)
        request.getSceneWithCompletionHandler { (scene, error) in
            DispatchQueue.main.async {
                self.isLoading = false
                if let error = error {
                    self.errorMessage = error.localizedDescription
                } else if let scene = scene {
                    self.lookAroundScene = scene
                } else {
                    self.errorMessage = "No scene found."
                }
            }
        }
    }
}
