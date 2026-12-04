import SwiftUI

@main
struct AppCraftStudioApp: App {
    @StateObject private var store = ProjectStore()
    
    var body: some Scene {
        WindowGroup {
            RootContentView()
                .environmentObject(store)
                .environment(\.layoutDirection, .rightToLeft)
                .preferredColorScheme(.dark)
        }
    }
}
