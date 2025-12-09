import SwiftUI

struct PostSessionSummaryView: View {
    @EnvironmentObject var vm: ViewModel

    var body: some View {
        VStack(spacing: 20) {
            Text("🎉 Session Complete")
                .font(.largeTitle)
                .bold()

            if let message = vm.outroMessage {
                Text("💬 \(message)")
                    .font(.body)
                    .padding()
                    .background(Color.yellow.opacity(0.2))
                    .cornerRadius(8)
            }

            if let score = vm.karaokeScore {
                KaraokeResultsView(score: score.score, pitch: score.pitch_accuracy, section: score.section)
            }

            if !vm.bauCuaResult.isEmpty {
                BauCuaResultsView(results: vm.bauCuaResult)
            }

            Button("Request Outro Again") {
                vm.requestOutroMessage()
            }
        }
        .padding()
    }
}

