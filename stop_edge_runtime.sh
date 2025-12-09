#!/bin/bash
# edge_FE/stop_edge_runtime.sh

set +e
source .env

echo "🛑 Stopping edge_runtime..."

# Stop Go gateway
if [ -f .gateway_pid ]; then
    kill $(cat .gateway_pid) && rm .gateway_pid
    echo "✅ Gateway process stopped"
else
    echo "⚠️ No running gateway process found"
fi

# Stop and remove Docker container
docker stop edgefe-nats 2>/dev/null && echo "🛑 NATS stopped"
docker rm edgefe-nats 2>/dev/null && echo "🗑️ NATS container removed"

# Shut down Simulator
echo "📴 Shutting down all simulators..."
xcrun simctl shutdown all

