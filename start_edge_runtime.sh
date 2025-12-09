#!/bin/bash
# edge_FE/start_edge_runtime.sh

set -e
source .env

echo "🚀 Starting EdgeFE runtime..."

# Start NATS container if not already running
echo "🐳 Starting NATS container..."
docker run -d --rm \
  --name edgefe-nats \
  -p ${NATS_PORT}:4222 \
  ${NATS_IMAGE} >/dev/null

# Start the Go gateway
echo "🟢 Launching Gateway service..."
go run $GATEWAY_ENTRY &
GATEWAY_PID=$!
echo $GATEWAY_PID > .gateway_pid

# Boot simulator
echo "📱 Booting iOS Simulator: $SIMULATOR_DEVICE"
xcrun simctl boot "$SIMULATOR_DEVICE" || true

# Build iOS app
echo "🏗️ Building $APP_NAME scheme..."
xcodebuild -scheme "$SCHEME" \
  -destination "platform=iOS Simulator,name=$SIMULATOR_DEVICE" \
  clean build

# Locate built .app
#APP_PATH=$(find ~/Library/Developer/Xcode/DerivedData -name "${APP_NAME}.app" -type d | head -n 1)
APP_PATH=~/Library/Developer/Xcode/DerivedData/EdgeFE-hhupuqnaervwxhaqrifnzmpyimbe/Build/Products/Debug-iphonesimulator/EdgeFE.app


if [[ ! -d "$APP_PATH" ]]; then
  echo "❌ .app bundle not found in DerivedData"
  exit 1
fi

# Validate Info.plist
PLIST="$APP_PATH/Info.plist"

if [[ ! -f "$PLIST" ]]; then
  echo "❌ Info.plist missing from $APP_PATH"
  exit 1
fi

# Extract CFBundleIdentifier
APP_BUNDLE_ID=$(/usr/libexec/PlistBuddy -c "Print :CFBundleIdentifier" "$PLIST" 2>/dev/null)

if [[ -z "$APP_BUNDLE_ID" ]]; then
  echo "❌ CFBundleIdentifier not found in $PLIST"
  echo "📄 Dumping Info.plist:"
  cat "$PLIST"
  exit 1
fi

echo "✅ Bundle ID: $APP_BUNDLE_ID"

# Launch app on booted simulator
echo "🚀 Installing and launching $APP_NAME on $SIMULATOR_DEVICE..."
xcrun simctl install booted "$APP_PATH"
xcrun simctl launch booted "$APP_BUNDLE_ID"

