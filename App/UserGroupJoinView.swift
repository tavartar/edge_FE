// edge_FE/App/UserGroupJoinView.swift
import SwiftUI
import MtvProtocol

struct UserGroupJoinView: View {
    @EnvironmentObject var vm: ViewModel
    @State private var userName = ""
    @State private var groupCode = ""

    var body: some View {
        VStack(spacing: 20) {
            Text("Join a Group").font(.headline)

            TextField("Your Name", text: $userName)
                .textFieldStyle(.roundedBorder)
            TextField("Group Code or New Group", text: $groupCode)
                .textFieldStyle(.roundedBorder)

            Button("Join") {
                vm.sendJoinRoom(userName: userName, groupCode: groupCode)
            }
            .disabled(userName.isEmpty || groupCode.isEmpty)
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }
}

