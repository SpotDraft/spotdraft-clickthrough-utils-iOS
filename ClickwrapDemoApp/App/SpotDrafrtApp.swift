import SwiftUI

// MARK: - SpotDraftApp

/// The main entry point for the SpotDraft Clickwrap iOS application.
@main
struct SpotDraftApp: App {
    
    // MARK: - Scene
    var body: some Scene {
        WindowGroup {
            // The root view of the application.
            RegisterView()
        }
    }
}
