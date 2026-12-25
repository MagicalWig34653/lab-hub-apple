import LabHubDesign
import SwiftUI

@main
struct DocsApp: App {
    var body: some Scene {
        WindowGroup {
            DocsRootView()
                .tint(HubPalette.accentText)
        }
    }
}
