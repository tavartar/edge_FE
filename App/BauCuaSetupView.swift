// edge_FE/App/BauCuaSetupView.swift
import SwiftUI
import MtvProtocol

struct BauCuaSetupView: View {
    @EnvironmentObject var vm: ViewModel

    @State private var sessionName = ""
    @State private var minBet = ""
    @State private var maxBet = ""
    @State private var rounds = ""
    @State private var currency = "Points"

    var body: some View {
        VStack(spacing: 20) {
            Text("Setup Bầu Cua Game").font(.title3).bold()

            TextField("Session Name", text: $sessionName)
                .textFieldStyle(.roundedBorder)

            TextField("Min Bet", text: $minBet)
                .keyboardType(.numberPad)
                .textFieldStyle(.roundedBorder)

            TextField("Max Bet", text: $maxBet)
                .keyboardType(.numberPad)
                .textFieldStyle(.roundedBorder)

            TextField("Rounds", text: $rounds)
                .keyboardType(.numberPad)
                .textFieldStyle(.roundedBorder)

            TextField("Currency (e.g. Points, Tokens)", text: $currency)
                .textFieldStyle(.roundedBorder)

            Button("Create Game Session") {
                vm.submitBauCuaSetup(sessionName: sessionName, minBet: minBet, maxBet: maxBet, rounds: rounds, currency: currency)
            }
            .disabled(sessionName.isEmpty || minBet.isEmpty || maxBet.isEmpty || rounds.isEmpty)
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }
}

