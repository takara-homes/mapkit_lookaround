import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum BadgePosition { bottomLeading, bottomTrailing }

class LookAroundPreview extends StatefulWidget {
  final double latitude;
  final double longitude;
  final bool allowsNavigation;
  final BadgePosition badgePosition;

  const LookAroundPreview({
    super.key,
    required this.latitude,
    required this.longitude,
    this.allowsNavigation = false,
    this.badgePosition = BadgePosition.bottomTrailing,
  });

  @override
  State<LookAroundPreview> createState() => _LookAroundPreviewState();
}

class _LookAroundPreviewState extends State<LookAroundPreview> {
  MethodChannel? _channel;

  @override
  Widget build(BuildContext context) {
    if (defaultTargetPlatform != TargetPlatform.iOS) {
      return const SizedBox.shrink();
    }

    final Map<String, dynamic> creationParams = <String, dynamic>{
      'latitude': widget.latitude,
      'longitude': widget.longitude,
      'allowsNavigation': widget.allowsNavigation,
      'badgePosition': widget.badgePosition.index,
    };

    return GestureDetector(
      onTap: () {
        _channel?.invokeMethod('presentFullScreen');
      },
      child: UiKitView(
        viewType: 'com.example/mapkit_lookaround_preview',
        layoutDirection: TextDirection.ltr,
        creationParams: creationParams,
        creationParamsCodec: const StandardMessageCodec(),
        onPlatformViewCreated: (int id) {
          _channel = MethodChannel('com.example/mapkit_lookaround_preview_$id');
        },
      ),
    );
  }
}
