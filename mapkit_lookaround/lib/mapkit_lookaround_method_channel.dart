import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'mapkit_lookaround_platform_interface.dart';

/// An implementation of [MapkitLookaroundPlatform] that uses method channels.
class MethodChannelMapkitLookaround extends MapkitLookaroundPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('mapkit_lookaround');

  @override
  Future<String?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<String>(
      'getPlatformVersion',
    );
    return version;
  }
}
