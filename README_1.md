
README.md

Path: edge_FE/README.md

# 🎧 EdgeFE - Fullstack Audio Gateway with iOS Frontend

This project connects a SwiftUI-based iOS frontend (`EdgeFE`) to a Go-based edge_runtime gateway using NATS.

---

## 📦 Directory Layout



edge_FE/
├── App/ # iOS frontend (SwiftUI)
├── Core/, Audio/ # Shared modules
├── gateway/ # Go edge_runtime
├── EdgeFE.xcodeproj/ # Xcode project
├── run_all_edge_runtime.sh # ✅ Launches edge_runtime + frontend
├── start_edge_runtime.sh # 🟡 Starts NATS and Go edge_runtime
├── stop_edge_runtime.sh # 🔴 Stops edge_runtime services
├── .env.example # Shared environment config template
└── README.md


---

## 🚀 Quickstart

1. Copy environment config:

   ```bash
   cp .env.example .env


Edit values as needed (SIMULATOR_DEVICE, NATS_PORT, etc.)

Start everything:

./run_all_edge_runtime.sh


This will:

Boot the simulator

Start NATS server

Launch Go edge_runtime (cmd/gateway)

Build and run the app in Xcode Simulator

Interact with the app in the iOS Simulator.

⚙️ Backend Scripts
Script	Description
start_edge_runtime.sh	Starts NATS and gateway
stop_edge_runtime.sh	Stops edge_runtime + cleans up
🛠️ Troubleshooting

If the simulator doesn't launch the app:

Verify bundle ID in Info.plist

Ensure scheme is correct in .env

Use xcrun simctl list to verify device name

Backend not reachable?

Check that Docker is running

Try docker ps to verify NATS is active

✅ Status

 App compiles and launches

 Backend starts and connects

 Can be run end-to-end via script

Happy hacking 🎉


---

## 🔐 Permissions
Make the scripts executable:

```bash
chmod +x run_all_edge_runtime.sh start_edge_runtime.sh stop_edge_runtime.sh
