import Foundation

enum AppPreferences {
    static let defaultDownloadPath = FileManager.default.urls(for: .picturesDirectory, in: .userDomainMask).first?
        .appendingPathComponent("iCloud Sync", isDirectory: true)
        .path ?? "\(NSHomeDirectory())/Pictures/iCloud Sync"
}
