// CommandTowerApp.swift — app entry point
import SwiftUI

@main
struct CommandTowerApp: App {
    @StateObject private var store = MatchStore()

    var body: some Scene {
        WindowGroup {
            HomeView()
                .environmentObject(store)
        }
    }
}
