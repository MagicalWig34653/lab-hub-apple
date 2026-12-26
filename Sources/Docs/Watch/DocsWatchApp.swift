import LabHubClient
import LabHubDesign
import SwiftUI

/// Watch app of "docs" (APP-M0 shell). The "n documents to clarify" notice and the complication follow in APP-M4a.
@main
struct DocsWatchApp: App {
    var body: some Scene {
        WindowGroup {
            VStack(spacing: 8) {
                Text("docs").font(HubType.heading(size: 20, relativeTo: .headline)).foregroundStyle(HubPalette.text)
                Text("Noch nicht verbunden").font(.footnote).foregroundStyle(HubPalette.secondaryText)
                Text("Die Adresse prüfst du am iPhone.")
                    .font(.footnote)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(HubPalette.secondaryText)
            }
            .containerBackground(HubPalette.background, for: .navigation)
        }
    }
}
