#
# To learn more about a Podspec see http://guides.cocoapods.org/syntax/podspec.html.
# Run `pod lib lint mapkit_lookaround.podspec` to validate before publishing.
#
Pod::Spec.new do |s|
  s.name             = 'mapkit_lookaround'
  s.version          = '0.0.1'
  s.summary          = 'A Flutter package to display Apple MapKit Lookaround previews and full-screen views on iOS.'
  s.description      = <<-DESC
A Flutter package to display Apple MapKit Lookaround previews and full-screen views on iOS.
                       DESC
  s.homepage         = 'https://github.com/your-github-account/mapkit_lookaround'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Your Company' => 'email@example.com' }
  s.source           = { :path => '.' }
  s.source_files = 'Classes/**/*'
  s.dependency 'Flutter'
  s.platform = :ios, '17.0'

  # Flutter.framework does not contain a i386 slice.
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.0'

  # If your plugin requires a privacy manifest, for example if it uses any
  # required reason APIs, update the PrivacyInfo.xcprivacy file to describe your
  # plugin's privacy impact, and then uncomment this line. For more information,
  # see https://developer.apple.com/documentation/bundleresources/privacy_manifest_files
  # s.resource_bundles = {'mapkit_lookaround_privacy' => ['Resources/PrivacyInfo.xcprivacy']}
end
