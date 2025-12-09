// edge_FE/App/BauCuaLeaderPanel.swift
import SwiftUI
import MtvProtocol

struct BauCuaLeaderPanel: View {
    @EnvironmentObject var vm: ViewModel

    @State private var isRoundActive = false
    @State private var rollResult: [String] = []

    var body: some View {
        VStack(spacing: 20) {
            Text("🎲 Bầu Cua Host Panel")
                .font(.headline)

            if isRoundActive {
                Button("Roll Dice") {
                    vm.rollBauCuaDice()
                }
                .buttonStyle(.borderedProminent)
            } else {
                Button("Start Round") {
                    isRoundActive = true
                    vm.openBauCuaBetting()
                }
                .buttonStyle(.bordered)
            }

            Button("Close Voting") {
                vm.closeBauCuaBetting()
            }

            if !rollResult.isEmpty {
                Text("🎯 Roll Result: \(rollResult.joined(separator: ", "))")
            }
        }
        .padding()
    }
}

