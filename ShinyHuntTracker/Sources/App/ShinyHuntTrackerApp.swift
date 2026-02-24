import SwiftUI

@main
struct ShinyHuntTrackerApp: App {
    @StateObject private var huntStore = HuntStore()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(huntStore)
        }
    }
}
