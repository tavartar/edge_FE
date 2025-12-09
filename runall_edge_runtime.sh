#!/bin/bash
# edge_FE/runall_edge_runtime.sh

source .env

echo "🚀 Launching edge_runtime and frontend..."

# Start backend and simulator
bash ./start_edge_runtime.sh

# Wait for simulator to stabilize
sleep 5

# Launch app in Simulator
echo "📦 Launching app '$APP_NAME' in simulator using scheme '$SCHEME'..."
xcodebuild \
  -scheme "$SCHEME" \
  -destination "platform=iOS Simulator,name=$SIMULATOR_DEVICE" \
  clean build

open -a Simulator

