import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'mapkit_lookaround_method_channel.dart';

abstract class MapkitLookaroundPlatform extends PlatformInterface {
  /// Constructs a MapkitLookaroundPlatform.
  MapkitLookaroundPlatform() : super(token: _token);

  static final Object _token = Object();

  static MapkitLookaroundPlatform _instance = MethodChannelMapkitLookaround();

  /// The default instance of [MapkitLookaroundPlatform] to use.
  ///
  /// Defaults to [MethodChannelMapkitLookaround].
  static MapkitLookaroundPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [MapkitLookaroundPlatform] when
  /// they register themselves.
  static set instance(MapkitLookaroundPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }
}
