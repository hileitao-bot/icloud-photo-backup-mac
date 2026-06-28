import SwiftUI

@main
struct iCloudPhotoSyncMacApp: App {
    @StateObject private var syncService = ICloudPDService()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(syncService)
                .frame(minWidth: 920, minHeight: 640)
        }
        .windowResizability(.contentMinSize)
    }
}
