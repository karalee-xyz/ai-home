import SwiftUI

@main
struct AIHomeApp: App {
    @StateObject private var locationService = LocationService()

    var body: some Scene {
        WindowGroup {
            HomeView()
                .environmentObject(locationService)
        }
    }
}
