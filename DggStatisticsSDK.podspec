Pod::Spec.new do |s|
  s.name             = 'DggStatisticsSDK'
  s.version          = '1.0.0'
  s.summary          = 'A lightweight iOS analytics SDK with AOP auto-tracking.'
  s.description      = <<-DESC
                       DggStatisticsSDK is a data collection tool for iOS apps.
                       It supports event tracking, user identification, and automatic 
                       page view tracking using Objective-C Runtime Swizzling.
                       DESC

  s.homepage         = 'https://github.com/ZhanLuo2024/iOS-Runtime-Analytics'
  s.license          = { :type => 'MIT', :file => 'LICENSE' }
  s.author           = { 'ZhanLuo' => 'your-email@example.com' }
  s.source           = { :git => 'https://github.com/ZhanLuo2024/iOS-Runtime-Analytics.git', :tag => s.version.to_s }

  s.ios.deployment_target = '10.0'
  s.source_files = 'DggStatisticsSDK/**/*.{h,m}'
  s.resources = 'DggStatisticsSDK/*.plist'
  
  s.frameworks = 'UIKit', 'Foundation', 'Security', 'CoreTelephony'
  s.requires_arc = true
end
