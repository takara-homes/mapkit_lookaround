import 'mapkit_lookaround_platform_interface.dart';

class MapkitLookaround {
  Future<String?> getPlatformVersion() {
    return MapkitLookaroundPlatform.instance.getPlatformVersion();
  }
}
