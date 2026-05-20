import SwiftUI
import MapKit
import Flutter

@available(iOS 16.0, *)
struct LookAroundSwiftUIView: View {
    let channel: FlutterMethodChannel
    let args: Any?

    @State private var lookAroundScene: MKLookAroundScene?
    @State private var isLoading = false
    @State private var errorMessage: String?

    private let latitude: Double
    private let longitude: Double
    private let allowsNavigation: Bool
    private let badgePosition: MKLookAroundBadgePosition

    init(channel: FlutterMethodChannel, args: Any?) {
        self.channel = channel
        self.args = args

        if let dict = args as? [String: Any] {
            self.latitude = dict["latitude"] as? Double ?? 0.0
            self.longitude = dict["longitude"] as? Double ?? 0.0
            self.allowsNavigation = dict["allowsNavigation"] as? Bool ?? false
            let badgeInt = dict["badgePosition"] as? Int ?? 0
            switch badgeInt {
            case 1:
                self.badgePosition = .topLeading
            case 2:
                self.badgePosition = .topTrailing
            default:
                self.badgePosition = .bottomTrailing
            }
        } else {
            self.latitude = 0.0
            self.longitude = 0.0
            self.allowsNavigation = false
            self.badgePosition = .bottomTrailing
        }
    }

    var body: some View {
        Group {
            if #available(iOS 17.0, *) {
                ios17Content
            } else {
                unsupportedVersionView
            }
        }
        .onAppear {
            if #available(iOS 17.0, *) {
                loadLookAroundScene()
            }
        }
    }
    
    @available(iOS 17.0, *)
    private var ios17Content: some View {
        Group {
            if isLoading {
                ProgressView("Loading Look Around...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let errorMessage = errorMessage {
                Text("Error: \(errorMessage)")
                    .foregroundColor(.red)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if lookAroundScene != nil {
                LookAroundPreview(
                    scene: $lookAroundScene,
                    allowsNavigation: allowsNavigation,
                    badgePosition: badgePosition
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .ignoresSafeArea(.all)
            } else {
                Text("No Look Around data available for this location.")
                    .padding()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }
    
    private var unsupportedVersionView: some View {
        // Return empty view on unsupported iOS versions
        Color.clear
            .frame(width: 0, height: 0)
    }


    @available(iOS 17.0, *)
    private func loadLookAroundScene() {
        isLoading = true
        errorMessage = nil
        lookAroundScene = nil

        let coordinate = CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
        print("🗺️ Loading Look Around for coordinate: \(coordinate.latitude), \(coordinate.longitude)")
        
        #if targetEnvironment(simulator)
        print("⚠️ Running on SIMULATOR - Look Around may show grey grid")
        #else
        print("📱 Running on REAL DEVICE")
        #endif

        let request = MKLookAroundSceneRequest(coordinate: coordinate)
        request.getSceneWithCompletionHandler { (scene, error) in
            DispatchQueue.main.async {
                self.isLoading = false
                if let error = error {
                    print("❌ Look Around error: \(error.localizedDescription)")
                    self.errorMessage = error.localizedDescription
                } else if let scene = scene {
                    print("✅ Look Around scene loaded successfully")
                    print("   Scene details: \(scene)")
                    self.lookAroundScene = scene
                } else {
                    print("⚠️ No Look Around scene found")
                    self.errorMessage = "No scene found."
                }
            }
        }
    }
}

