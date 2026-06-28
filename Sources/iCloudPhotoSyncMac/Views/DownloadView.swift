import SwiftUI

struct DownloadView: View {
    @EnvironmentObject private var syncService: ICloudPDService

    let appleID: String
    let applePassword: String
    let domain: String
    @Binding var downloadDirectory: String
    let downloadAmount: DownloadAmount
    let setDownloadAmount: (DownloadAmount) -> Void
    @Binding var skipVideos: Bool
    @Binding var skipLivePhotos: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Form {
                Section("下载") {
                    HStack {
                        TextField("保存目录", text: $downloadDirectory)
                        Button("选择...") {
                            if let url = DirectoryPicker.chooseDirectory() {
                                downloadDirectory = url.path
                            }
                        }
                    }

                    Picker("数量", selection: Binding(get: {
                        downloadAmount
                    }, set: {
                        setDownloadAmount($0)
                    })) {
                        ForEach(DownloadAmount.allCases) { amount in
                            Text(amount.title).tag(amount)
                        }
                    }

                    Toggle("跳过视频", isOn: $skipVideos)
                    Toggle("跳过 Live Photo", isOn: $skipLivePhotos)
                }

                Section {
                    if syncService.phase.isRunning {
                        Button("取消下载", role: .cancel) {
                            syncService.cancel()
                        }
                        .controlSize(.large)
                    } else {
                        Button("开始下载") {
                            startDownload()
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                        .disabled(!canDownload)
                    }

                    if let message = validationMessage {
                        Text(message)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .formStyle(.grouped)

            LogPanel()
        }
        .padding(20)
        .navigationTitle("下载")
    }

    private var canDownload: Bool {
        !appleID.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !downloadDirectory.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !syncService.phase.isRunning
    }

    private var validationMessage: String? {
        if appleID.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return "请先在设置里填写 Apple ID。"
        }
        if downloadDirectory.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return "请选择下载目录。"
        }
        return nil
    }

    private func startDownload() {
        let options = MediaOptions(
            skipVideos: skipVideos,
            skipLivePhotos: skipLivePhotos,
            downloadAmount: downloadAmount
        )

        Task {
            await syncService.download(
                appleID: appleID,
                password: applePassword,
                domain: domain,
                directory: downloadDirectory,
                options: options
            )
        }
    }
}
