// edge_FE/App/AppMain.swift
import SwiftUI

@main
struct EdgeFEApp: App {
    init() {
        print("🚀 EdgeFEApp launched")
    }
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(ViewModel())
        }
    }
}
