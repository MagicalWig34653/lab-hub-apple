import LabHubDesign
import SwiftUI

@main
struct DocsApp: App {
    var body: some Scene {
        WindowGroup {
            DocsRootView()
                .tint(HubPalette.accentText)
            #if DEBUG
                // UI tests only: the Xcode 27.1 simulator accepts XCUIDevice's dark switch without applying it.
                .preferredColorScheme(ProcessInfo.processInfo.arguments.contains("-hub-dark") ? .dark : nil)
            #endif
        }
        #if os(macOS)
        .windowResizability(.contentMinSize)
        #endif
    }
}
