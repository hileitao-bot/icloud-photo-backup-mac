import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var syncService: ICloudPDService
    @SceneStorage("selection") private var selection = AppSection.settings

    @AppStorage("appleID") private var appleID = ""
    @AppStorage("domain") private var domain = "cn"
    @AppStorage("downloadDirectory") private var downloadDirectory = AppPreferences.defaultDownloadPath
    @AppStorage("downloadAmount") private var downloadAmountRaw = DownloadAmount.recent100.rawValue
    @AppStorage("skipVideos") private var skipVideos = false
    @AppStorage("skipLivePhotos") private var skipLivePhotos = false

    @State private var applePassword = ""
    @State private var mfaCode = ""

    var body: some View {
        NavigationSplitView {
            List(AppSection.allCases, selection: $selection) { section in
                Label(section.title, systemImage: section.icon)
                    .tag(section)
            }
            .listStyle(.sidebar)
            .navigationTitle("iCloud 照片备份")
        } detail: {
            detailView
                .toolbar {
                    ToolbarItem(placement: .primaryAction) {
                        StatusPill(phase: syncService.phase)
                    }
                }
        }
    }

    @ViewBuilder
    private var detailView: some View {
        switch selection {
        case .settings:
            SettingsView(
                appleID: $appleID,
                applePassword: $applePassword,
                domain: $domain,
                downloadDirectory: $downloadDirectory,
                toolStatus: syncService.toolStatus
            )
        case .authentication:
            AuthenticationView(
                appleID: appleID,
                applePassword: applePassword,
                domain: domain,
                mfaCode: $mfaCode
            )
        case .download:
            DownloadView(
                appleID: appleID,
                applePassword: applePassword,
                domain: domain,
                downloadDirectory: $downloadDirectory,
                downloadAmount: downloadAmount,
                setDownloadAmount: { downloadAmountRaw = $0.rawValue },
                skipVideos: $skipVideos,
                skipLivePhotos: $skipLivePhotos
            )
        case .logs:
            LogView()
        }
    }

    private var downloadAmount: DownloadAmount {
        DownloadAmount(rawValue: downloadAmountRaw) ?? .recent100
    }
}

private struct StatusPill: View {
    let phase: SyncPhase

    var body: some View {
        Label(title, systemImage: icon)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(background, in: Capsule())
    }

    private var title: String {
        switch phase {
        case .idle:
            "待机"
        case .authenticating:
            "认证中"
        case .waitingForCode:
            "等待验证码"
        case .downloading:
            "下载中"
        case .succeeded:
            "完成"
        case .failed:
            "失败"
        }
    }

    private var icon: String {
        switch phase {
        case .idle:
            "clock"
        case .authenticating, .downloading:
            "arrow.triangle.2.circlepath"
        case .waitingForCode:
            "key"
        case .succeeded:
            "checkmark.circle"
        case .failed:
            "xmark.octagon"
        }
    }

    private var background: Color {
        switch phase {
        case .idle:
            .secondary.opacity(0.14)
        case .authenticating, .waitingForCode, .downloading:
            .blue.opacity(0.16)
        case .succeeded:
            .green.opacity(0.18)
        case .failed:
            .red.opacity(0.18)
        }
    }
}
