// edge_FE/App/KaraokeLeaderPanel.swift
import SwiftUI
import MtvProtocol

struct KaraokeLeaderPanel: View {
    @EnvironmentObject var vm: ViewModel
    @State private var nextPerformer: String = ""

    var body: some View {
        VStack(spacing: 16) {
            Text("🎤 Karaoke Control Panel")
                .font(.headline)

            TextField("Next Performer", text: $nextPerformer)
                .textFieldStyle(.roundedBorder)

            Button("Start Song") {
                vm.startKaraokeSong(singerID: nextPerformer)
            }
            .buttonStyle(.borderedProminent)

            Button("Complete Song") {
                vm.completeKaraokeSong(songID: "demo123")
            }
            .buttonStyle(.bordered)
        }
        .padding()
    }
}

