require File.join(__dir__, "ios", "channel_io_sdk")

# Native iOS SDK pinned for this package. Update both together when bumping;
# the checksum is the SHA-256 of https://mobile-static.channel.io/ios/<version>/cocoapod-xcframework.zip.
channel_io_sdk_version = "13.3.6"
channel_io_sdk_sha256 = "4ffdbe7c0af43caa264ca79127683b6aa075d5a73dd34ccf24e1b4c7b053d239"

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
