import Foundation

enum DownloadAmount: String, CaseIterable, Identifiable {
    case recent100
    case recent1000
    case all

    var id: String { rawValue }

    var title: String {
        switch self {
        case .recent100:
            "最近 100 个"
        case .recent1000:
            "最近 1000 个"
        case .all:
            "全部"
        }
    }

    var recentValue: Int? {
        switch self {
        case .recent100:
            100
        case .recent1000:
            1000
        case .all:
            nil
        }
    }
}
