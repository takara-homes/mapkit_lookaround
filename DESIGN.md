# MapKit Lookaround Flutter Package Design

## 1. Overview

This document outlines the design for a Flutter package named `mapkit_lookaround`. The package will provide a Flutter widget that embeds the native iOS `LookAroundPreview` from Apple's MapKit framework. This widget is intended for iOS only and will display a street-level panoramic view of a specified geographic coordinate.

The package will offer two main functionalities:
1.  A small, embeddable preview widget (`LookAroundPreview`) that shows a static, non-interactive glimpse of the Look Around scene.
2.  The ability to launch a full-screen, interactive Look Around experience (`LookAroundViewController`) when the user taps on the preview widget.

## 2. Detailed Analysis

### Problem

Flutter's cross-platform nature means it lacks built-in support for platform-specific UI components like Apple's MapKit Look Around. Developers building applications that require this immersive, street-level view (such as real estate or travel apps) currently have no straightforward way to integrate it into their Flutter apps. The existing `flutter_look_around` package is outdated and may not be suitable for modern Flutter projects.

### Goal

The goal is to create a new, well-maintained Flutter package that provides an easy-to-use widget for displaying MapKit's Look Around functionality on iOS. The package should be performant, adhere to modern Flutter and Swift best practices, and provide a seamless user experience.

### Key Requirements

- The primary deliverable is a Flutter widget, `LookAroundPreview`.
- The widget must accept `latitude` and `longitude` to specify the location.
- The widget must be customizable, exposing properties like `allowsNavigation` and `badgePosition`.
- Tapping the preview widget must present a full-screen, interactive Look Around view.
- On non-iOS platforms, the widget must render as an empty space (`SizedBox.shrink()`).
- The implementation must use Flutter's platform view mechanism to embed the native SwiftUI view.

## 3. Alternatives Considered

### 1. Update the Existing `flutter_look_around` Package

- **Description:** Fork the existing `quonji/flutter_look_around` repository and update its dependencies, fix any outstanding issues, and add the new features.
- **Pros:** Might provide a faster starting point.
- **Cons:** The package is several years old, uses outdated dependencies (Swift 4, old Flutter versions), and may have a suboptimal architecture. Bringing it up to modern standards could be more work than starting fresh. It also has licensing implications that would need to be carefully reviewed.
- **Decision:** Rejected in favor of a clean implementation to ensure maintainability, use of modern APIs, and a clear licensing situation.

### 2. Use UIKit Directly without SwiftUI

- **Description:** Implement the native view using `UIView` and `MKLookAroundViewController` directly, without wrapping the preview in a SwiftUI `UIHostingController`.
- **Pros:** Might offer slightly better performance by avoiding the SwiftUI-to-UIKit bridge.
- **Cons:** SwiftUI provides a more modern and declarative API for building views like `LookAroundPreview`. The performance difference for this use case is likely negligible.
- **Decision:** Rejected. Using SwiftUI with `UIHostingController` is the standard and recommended approach for embedding SwiftUI views in a UIKit context, which is what Flutter's platform view system requires.

## 4. Detailed Design

The architecture will consist of a Flutter frontend and a native iOS backend communicating via Flutter's platform channel mechanism.

### Flutter Widget (`LookAroundPreview`)

The public-facing widget will be a `StatelessWidget`.

```dart
import 'package:flutter/widgets.dart';

class LookAroundPreview extends StatelessWidget {
  final double latitude;
  final double longitude;
  final bool allowsNavigation;
  final BadgePosition badgePosition;

  const LookAroundPreview({
    Key? key,
    required this.latitude,
    required this.longitude,
    this.allowsNavigation = false,
    this.badgePosition = BadgePosition.bottomTrailing,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Implementation details...
  }
}

enum BadgePosition {
  bottomLeading,
  bottomTrailing,
}
```

- **Platform Check:** The `build` method will first check if the platform is iOS. If not, it will return `SizedBox.shrink()`.
- **PlatformViewLink:** On iOS, it will use a `PlatformViewLink` to embed the native view.
- **`UiKitView`:** The `UiKitView` will be configured with a unique `viewType` (e.g., `com.example/mapkit_lookaround_preview`).
- **Creation Parameters:** The `latitude`, `longitude`, `allowsNavigation`, and `badgePosition` will be passed to the native side as creation parameters.
- **Gesture Detection:** The widget will be wrapped in a `GestureDetector` to listen for `onTap` events. When a tap occurs, it will invoke a method on the platform channel to trigger the presentation of the full-screen view.

### Native iOS Implementation (Swift)

The native side will be implemented in Swift.

1.  **`MapKitLookaroundPlugin.swift`:** This will be the main plugin entry point, responsible for registering the platform view factory.

2.  **`LookAroundPlatformViewFactory.swift`:**
    - Conforms to `FlutterPlatformViewFactory`.
    - Creates and returns an instance of `LookAroundPlatformView`.

3.  **`LookAroundPlatformView.swift`:**
    - Conforms to `FlutterPlatformView`.
    - Manages the lifecycle of the native view.
    - It will hold an instance of `UIHostingController` which hosts our SwiftUI view.
    - It will parse the creation parameters (`latitude`, etc.) and pass them to the SwiftUI view.
    - It will set up a `MethodChannel` to listen for the "presentFullScreen" command from Flutter.

4.  **`LookAroundSwiftUIView.swift`:**
    - A SwiftUI `View`.
    - It will receive the coordinates and customization options.
    - It will use `@State` to manage the `MKLookAroundScene`.
    - In its `onAppear` modifier, it will initiate an `MKLookAroundSceneRequest` to fetch the scene for the given coordinates.
    - The body will display a `ProgressView` while loading, an error message on failure, or the `LookAroundPreview(scene: ...)` on success.

5.  **Full-Screen Presentation Logic:**
    - When the `LookAroundPlatformView` receives the "presentFullScreen" method call, it will:
        1.  Fetch the `MKLookAroundScene` again (or retrieve the one already fetched).
        2.  Create an instance of `MKLookAroundViewController` with the scene.
        3.  Find the top-most `UIViewController` in the application's key window.
        4.  Present the `MKLookAroundViewController` modally using `present(viewController, animated: true)`.

### Diagrams

#### Component Diagram

```mermaid
graph TD
    subgraph Flutter
        A[LookAroundPreview Widget] --> B{GestureDetector};
        B --> C[PlatformViewLink];
        C --> D[UiKitView];
    end

    subgraph "Platform Channel"
        D -- Creation & Method Calls --> E;
    end

    subgraph "Native iOS (Swift)"
        E[LookAroundPlatformView] --> F[UIHostingController];
        F --> G[LookAroundSwiftUIView];
        G --> H[SwiftUI.LookAroundPreview];
        E -- Presents --> I[MKLookAroundViewController];
    end

    A -- Contains --> D;
    style E fill:#f9f,stroke:#333,stroke-width:2px
    style I fill:#ccf,stroke:#333,stroke-width:2px
```

#### Sequence Diagram (Tap to Full-Screen)

```mermaid
sequenceDiagram
    participant User
    participant FlutterWidget as LookAroundPreview (Flutter)
    participant PlatformChannel
    participant NativeView as LookAroundPlatformView (Swift)
    participant RootVC as Root UIViewController

    User->>+FlutterWidget: Taps on preview
    FlutterWidget->>+PlatformChannel: invokeMethod("presentFullScreen")
    PlatformChannel->>+NativeView: "presentFullScreen" call received
    NativeView->>NativeView: Get MKLookAroundScene
    NativeView->>RootVC: Find top-most ViewController
    NativeView->>+RootVC: present(MKLookAroundViewController)
    RootVC-->>-NativeView: Presentation complete
    PlatformChannel-->>-FlutterWidget: (Optional) Ack
    FlutterWidget-->>-User: Full-screen Look Around is displayed
```

## 5. Summary

The proposed design provides a robust and modern architecture for integrating MapKit's Look Around feature into a Flutter application. By leveraging `PlatformViewLink` and a SwiftUI-based implementation on the native side, the package will be efficient and maintainable. The clear separation between the preview widget and the full-screen presentation logic ensures a clean and intuitive API for the Flutter developer.

## 6. References

- [LookAroundPreview - Apple Developer Documentation](https://developer.apple.com/documentation/mapkit/lookaroundpreview)
- [MKLookAroundViewController - Apple Developer Documentation](https://developer.apple.com/documentation/mapkit/mklookaroundviewcontroller)
- [Hosting native views in your Flutter app - flutter.dev](https://docs.flutter.dev/platform-integration/ios/platform-views)
- [PlatformViewLink class - Flutter API docs](https://api.flutter.dev/flutter/widgets/PlatformViewLink-class.html)
