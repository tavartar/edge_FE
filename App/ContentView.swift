// ContentView.swift
import SwiftUI

struct ContentView: View {
    @EnvironmentObject var vm: ViewModel
    @State private var isLeader: Bool = false
    @State private var selectedMode: SessionMode = .karaoke

    var body: some View {
        NavigationView {
            VStack(spacing: 30) {

                Text("Edge FE Demo")
                    .font(.largeTitle)
                    .bold()

                // Connection Status
                HStack {
                    Circle()
                        .fill(vm.isConnected ? Color.green : Color.red)
                        .frame(width: 14, height: 14)

                    Text(vm.isConnected ? "Connected" : "Disconnected")
                        .font(.headline)
                }

                // Session ID Input
                VStack(alignment: .leading) {
                    Text("Session ID")
                    TextField("Enter Session ID", text: $vm.sessionID)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                }.padding(.horizontal)

                // Audio Level Meter
                AudioLevelMeter(level: vm.audioLevel)
                    .frame(height: 20)
                    .padding(.horizontal)

                // Buttons
                HStack(spacing: 20) {
                    Button("Connect WS") {
                        vm.connectWS()
                    }
                    .buttonStyle(.borderedProminent)

                    Button("Start Audio") {
                        vm.startAudio()
                    }
                    .buttonStyle(.bordered)
                }

                Button("Stop Audio") {
                    vm.stopAudio()
                }
                .buttonStyle(.bordered)

                // Role Selector
                RoleSelectionView(isLeader: $isLeader)

                // Demo Mode Picker
                Picker("Demo Mode", selection: $selectedMode) {
                    Text("Karaoke").tag(SessionMode.karaoke)
                    Text("Bầu Cua").tag(SessionMode.bauCua)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                // Phase-based View Routing
                switch vm.currentPhase {
                case .pre:
                    if isLeader {
                        if selectedMode == .karaoke {
                            KaraokeLeaderPanel()
                        } else if selectedMode == .bauCua {
                            BauCuaLeaderPanel()
                        }
                    } else {
                        Text("Waiting for leader to start the session...")
                            .foregroundColor(.gray)
                            .italic()
                    }

                case .inSession:
                    Text("🎬 Session in progress...")
                        .font(.title2)
                        .foregroundColor(.blue)

                case .post:
                    PostSessionSummaryView()

                default:
                    EmptyView()
                }

                Spacer()
            }
            .padding()
            .navigationTitle("Edge FE")
        }
    }
}

