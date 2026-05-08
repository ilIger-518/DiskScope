import SwiftUI
import UI

@main
struct DiskScopeApp: App {
    var body: some Scene {
        WindowGroup {
            AppShellView()
        }

        Settings {
            Text("DiskScope Settings")
                .padding()
        }
    }
}
