#
# To learn more about a Podspec see http://guides.cocoapods.org/syntax/podspec.html.
# Run `pod lib lint mapkit_lookaround.podspec` to validate before publishing.
#
Pod::Spec.new do |s|
  s.name             = 'mapkit_lookaround'
  s.version          = '0.2.6'
  s.summary          = 'A Flutter package to display Apple MapKit Lookaround previews and full-screen views on iOS.'
  s.description      = <<-DESC
A Flutter package to display Apple MapKit Lookaround previews and full-screen views on iOS.
                       DESC
  s.homepage         = 'https://github.com/your-github-account/mapkit_lookaround'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Your Company' => 'email@example.com' }
  s.source           = { :path => '.' }
  s.source_files = 'mapkit_lookaround/Sources/mapkit_lookaround/**/*.swift'
  s.dependency 'Flutter'
  s.platform = :ios, '15.0'

  # Flutter.framework does not contain a i386 slice.
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.0'

  s.resource_bundles = {
    'mapkit_lookaround_privacy' => ['mapkit_lookaround/Sources/mapkit_lookaround/PrivacyInfo.xcprivacy']
  }
end
