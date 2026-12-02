require 'digest'
require 'fileutils'
require 'tmpdir'

# ChannelIOSDK is no longer published to the CocoaPods trunk (read-only since 2026-12-02).
# Download the xcframework zip for the pinned version from mobile-static.channel.io,
# verify its SHA-256, and vendor it from this package so app Podfiles need no extra source.
module ChannelIOSdk
  ZIP_URL = 'https://mobile-static.channel.io/ios/%s/cocoapod-xcframework.zip'.freeze
  FRAMEWORK_NAME = 'ChannelIOFront.xcframework'.freeze
  SDK_DIR = 'channel-io-sdk'.freeze

  module_function

  # Returns the xcframework path relative to package_root, for s.vendored_frameworks.
  def install_xcframework(version:, sha256:, package_root:)
    relative_path = File.join(SDK_DIR, version, FRAMEWORK_NAME)
    framework_path = File.join(package_root, relative_path)
    unless File.exist?(File.join(framework_path, 'Info.plist'))
      extract(cached_zip(version, sha256), File.dirname(framework_path))
      remove_other_versions(File.join(package_root, SDK_DIR), version)
    end
    relative_path
  end

  def remove_other_versions(sdk_root, version)
    (Dir.children(sdk_root) - [version]).each { |entry| FileUtils.rm_rf(File.join(sdk_root, entry)) }
  end

  def log(message)
    defined?(Pod::UI) ? Pod::UI.puts(message) : puts(message)
  end

  def cache_dir
    ENV['CHANNEL_IO_SDK_CACHE_DIR'] || File.join(Dir.home, 'Library', 'Caches', 'react-native-channel-plugin')
  end

  def cached_zip(version, sha256)
    zip_path = File.join(cache_dir, version, 'cocoapod-xcframework.zip')
    return zip_path if File.exist?(zip_path) && Digest::SHA256.file(zip_path).hexdigest == sha256

    url = format(ZIP_URL, version)
    download_path = "#{zip_path}.download"
    FileUtils.mkdir_p(File.dirname(zip_path))
    log "[ChannelIO] Downloading ChannelIOSDK #{version} from #{url}"
    unless system('curl', '--fail', '--silent', '--show-error', '--location', '--retry', '3', '--output', download_path, url)
      FileUtils.rm_f(download_path)
      raise "[ChannelIO] Could not download #{url}. Check your network, or place the zip at #{zip_path} " \
            '(set CHANNEL_IO_SDK_CACHE_DIR to use another cache directory).'
    end

    actual = Digest::SHA256.file(download_path).hexdigest
    unless actual == sha256
      FileUtils.rm_f(download_path)
      raise "[ChannelIO] Checksum mismatch for #{url}: expected #{sha256}, got #{actual}."
    end
    File.rename(download_path, zip_path)
    zip_path
  end

  # The zip holds ChannelIOFront/ChannelIOFront.xcframework (plus dSYMs and LICENSE).
  def extract(zip_path, destination)
    FileUtils.mkdir_p(destination)
    Dir.mktmpdir('extract-', destination) do |tmp|
      raise "[ChannelIO] Could not unzip #{zip_path}." unless system('unzip', '-q', zip_path, '-d', tmp)

      source = File.join(tmp, 'ChannelIOFront', FRAMEWORK_NAME)
      raise "[ChannelIO] #{zip_path} does not contain ChannelIOFront/#{FRAMEWORK_NAME}." unless File.directory?(source)

      target = File.join(destination, FRAMEWORK_NAME)
      FileUtils.rm_rf(target)
      File.rename(source, target)
    end
  end
end
