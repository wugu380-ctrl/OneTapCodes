#!/bin/zsh
# Local checks only. No upload, signing credentials, or physical iPhone required.
set -eu
cd "$(dirname "$0")"
if [[ "$(uname -s)" != Darwin ]] || ! xcodebuild -version; then
  echo '请在已安装完整版 Xcode 的 macOS 上运行此检查。' >&2
  exit 1
fi
echo '1/2  SwiftPM · 演示数据单元测试'
swift test
echo '2/2  Xcode · 通用 iOS 模拟器构建'
xcodebuild -project OneTapCodes.xcodeproj -scheme OneTapCodes \
  -configuration Debug -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath "$PWD/.build/Simulator" \
  CODE_SIGNING_ALLOWED=NO build
echo '已完成逻辑测试和模拟器构建。仍需在设备中检查大字、旁白、玻璃外观和触控。'
