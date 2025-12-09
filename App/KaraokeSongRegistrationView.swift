// edge_FE/App/KaraokeSongRegistrationView.swift
import SwiftUI
import MtvProtocol

struct KaraokeSongRegistrationView: View {
    @EnvironmentObject var vm: ViewModel

    @State private var songTitle = ""
    @State private var youtubeURL = ""
    @State private var tone = "Male"
    @State private var producer = ""

    let toneOptions = ["Male", "Female"]

    var body: some View {
        VStack(spacing: 20) {
            Text("Karaoke Song Registration").font(.title3).bold()

            TextField("Song Title", text: $songTitle)
                .textFieldStyle(.roundedBorder)

            TextField("YouTube Link/ID (Optional)", text: $youtubeURL)
                .textFieldStyle(.roundedBorder)

            Picker("Tone", selection: $tone) {
                ForEach(toneOptions, id: \.self) {
                    Text($0)
                }
            }

            TextField("Producer", text: $producer)
                .textFieldStyle(.roundedBorder)

            Button("Submit Song") {
                vm.submitKaraokeSong(title: songTitle, youtubeURL: youtubeURL, tone: tone, producer: producer)
            }
            .disabled(songTitle.isEmpty)
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }
}

