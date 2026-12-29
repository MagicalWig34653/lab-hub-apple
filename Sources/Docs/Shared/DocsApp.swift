import LabHubDesign
import SwiftUI

@main
struct DocsApp: App {
    var body: some Scene {
        WindowGroup {
            DocsRootView()
                .tint(HubPalette.accentText)
            #if DEBUG
                // UI tests only: simulators accept XCUIDevice's appearance switch without always applying it.
                .preferredColorScheme(testAppearance)
            #endif
        }
        #if os(macOS)
        .windowResizability(.contentMinSize)
        .commands { SidebarCommands() }
        #endif
    }

    #if DEBUG
    private var testAppearance: ColorScheme? {
        let arguments = ProcessInfo.processInfo.arguments
        return arguments.contains("-hub-dark") ? .dark : arguments.contains("-hub-light") ? .light : nil
    }
    #endif
}
