import Foundation

enum SyncPhase: Equatable {
    case idle
    case authenticating
    case waitingForCode
    case downloading
    case succeeded
    case failed(String)

    var isRunning: Bool {
        switch self {
        case .authenticating, .waitingForCode, .downloading:
            true
        case .idle, .succeeded, .failed:
            false
        }
    }
}
