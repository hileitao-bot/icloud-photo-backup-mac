import SwiftUI

struct SettingsView: View {
    @Binding var appleID: String
    @Binding var applePassword: String
    @Binding var domain: String
    @Binding var downloadDirectory: String

    let toolStatus: String

    var body: some View {
        Form {
            Section("账号") {
                TextField("Apple ID", text: $appleID)
                SecureField("Apple ID 密码", text: $applePassword)
                Picker("iCloud 区域", selection: $domain) {
                    Text("中国大陆").tag("cn")
                    Text("全球").tag("com")
                }
            }

            Section("保存位置") {
                HStack {
                    TextField("下载目录", text: $downloadDirectory)
                    Button("选择...") {
                        if let url = DirectoryPicker.chooseDirectory() {
                            downloadDirectory = url.path
                        }
                    }
                }
            }

            Section("工具") {
                Label(toolStatus, systemImage: toolStatus.contains("未找到") ? "exclamationmark.triangle" : "checkmark.circle")
                if toolStatus.contains("未找到") {
                    Text("当前 MVP 需要先安装 icloudpd。可在终端执行：brew install icloudpd")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .formStyle(.grouped)
        .padding(20)
        .navigationTitle("设置")
    }
}
