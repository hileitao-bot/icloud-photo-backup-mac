import SwiftUI

struct AuthenticationView: View {
    @EnvironmentObject private var syncService: ICloudPDService

    let appleID: String
    let applePassword: String
    let domain: String

    @Binding var mfaCode: String

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Form {
                Section("认证") {
                    LabeledContent("Apple ID", value: appleID.isEmpty ? "未填写" : appleID)
                    LabeledContent("区域", value: domain == "cn" ? "中国大陆" : "全球")
                    TextField("六位验证码", text: $mfaCode)
                        .disabled(syncService.phase != .waitingForCode)
                }

                Section {
                    if syncService.phase == .waitingForCode {
                        Button("提交验证码") {
                            syncService.submitMFACode(mfaCode)
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                        .disabled(mfaCode.filter(\.isNumber).count < 6)
                    } else if syncService.phase.isRunning {
                        Button("取消", role: .cancel) {
                            syncService.cancel()
                        }
                        .controlSize(.large)
                    } else {
                        Button("开始认证") {
                            Task {
                                await syncService.authenticate(
                                    appleID: appleID,
                                    password: applePassword,
                                    domain: domain
                                )
                            }
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                        .disabled(!canAuthenticate)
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
        .navigationTitle("认证")
    }

    private var canAuthenticate: Bool {
        !appleID.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !applePassword.isEmpty
            && !syncService.phase.isRunning
    }

    private var validationMessage: String? {
        if syncService.phase == .waitingForCode {
            return "输入 Apple 设备上显示的验证码。"
        }
        if appleID.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return "请先在设置里填写 Apple ID。"
        }
        if applePassword.isEmpty {
            return "请先在设置里填写 Apple ID 密码。"
        }
        return nil
    }
}
