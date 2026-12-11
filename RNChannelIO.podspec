require File.join(__dir__, "ios", "channel_io_sdk")

channel_io_sdk_version = "13.4.3"
channel_io_sdk_sha256 = "df703bdbd5adb69493bacd5e03657aca4fe58ee13ee8278d982464a3d222db9e"

Pod::Spec.new do |s|
  s.name         = "RNChannelIO"
  s.version      = "0.6.0"
  s.summary      = "RNChannelIO"
  s.description  = "channel plugin for react native"
  s.homepage     = "https://channel.io"
  s.license      = { :type => "SDK", :file => "LICENSE" }
  s.author       = { 'Channel Corp.' => 'eng@channel.io', 'Channel Corp. iOS' => 'ios@channel.io' }
  s.platform     = :ios, "15.0"
  s.source       = { :git => "https://github.com/zoyi/react-native-channel-io.git" }
  s.source_files = "ios/**/*.{h,m}"
  s.requires_arc = true
  s.swift_version = '5.0'

  s.ios.deployment_target = '15.0'
  
  s.dependency "React"

  s.vendored_frameworks = ChannelIOSdk.install_xcframework(
    version: channel_io_sdk_version,
    sha256: channel_io_sdk_sha256,
    package_root: __dir__
  )

end
