import SwiftUI
import SweepUI

struct SweepApp: App {
    var body: some Scene {
        Window("AXO Sweep", id: "sweep") {
            Dashboard(demo: CommandLine.arguments.contains("--demo"))
                .preferredColorScheme(.dark)
        }
        .defaultSize(width: 980, height: 704)
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentMinSize)
    }
}

SweepApp.main()
