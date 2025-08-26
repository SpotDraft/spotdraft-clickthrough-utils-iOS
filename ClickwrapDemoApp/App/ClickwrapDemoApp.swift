import SwiftUI

/**
 The main entry point for the Clickwrap Demo Application.
 */
@main
struct ClickwrapDemoApp: App {
    /// for an app's UI on platforms like iOS and iPadOS. The `LandingView` is set as the
    /// root view, meaning it's the first screen the user will see when the app launches.
    var body: some Scene {
        WindowGroup {
            LandingView()
        }
    }
}
