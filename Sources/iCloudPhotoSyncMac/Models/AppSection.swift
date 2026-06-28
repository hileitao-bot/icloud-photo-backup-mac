import Foundation

enum AppSection: String, CaseIterable, Identifiable {
    case settings
    case authentication
    case download
    case logs

    var id: String { rawValue }

    var title: String {
        switch self {
        case .settings:
            "设置"
        case .authentication:
            "认证"
        case .download:
            "下载"
        case .logs:
            "日志"
        }
    }

    var icon: String {
        switch self {
        case .settings:
            "gearshape"
        case .authentication:
            "key"
        case .download:
            "arrow.down.circle"
        case .logs:
            "doc.text"
        }
    }
}
