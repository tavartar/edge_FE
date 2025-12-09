// edge_FE/App/RoleSelectionView.swift
import SwiftUI

struct RoleSelectionView: View {
    @Binding var isLeader: Bool

    var body: some View {
        VStack(spacing: 16) {
            Text("Select Role")
                .font(.title2)
                .bold()

            Picker("Role", selection: $isLeader) {
                Text("Leader").tag(true)
                Text("Member").tag(false)
            }
            .pickerStyle(.segmented)
        }
        .padding()
    }
}

