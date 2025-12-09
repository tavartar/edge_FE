// edge_FE/App/KaraokeResultsView.swift
import SwiftUI
import MtvProtocol

struct KaraokeResultsView: View {
    let score: Double
    let pitch: Double
    let section: String

    var body: some View {
        VStack(spacing: 20) {
            Text("🎤 Karaoke Score")
                .font(.title2).bold()

            Text("Section: \(section)")
            Text("Pitch Accuracy: \(pitch, specifier: "%.2f")%")
            Text("Total Score: \(score, specifier: "%.2f")")

            Spacer()
        }
        .padding()
    }
}

