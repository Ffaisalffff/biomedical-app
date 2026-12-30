import SwiftUI

@main
struct BiomedicalApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(\.layoutDirection, .rightToLeft)
        }
    }
}
