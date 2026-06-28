import Foundation

@MainActor
final class ICloudPDService: ObservableObject {
    @Published var output = ""
    @Published var phase: SyncPhase = .idle

    private var process: Process?
    private var stdin: Pipe?

    var toolStatus: String {
        if FileManager.default.isExecutableFile(atPath: toolPath) {
            "内置 icloudpd 可用"
        } else if resolveExternalTool() != nil {
            "使用系统 icloudpd"
        } else {
            "未找到 icloudpd"
        }
    }

    func authenticate(appleID: String, password: String, domain: String) async {
        guard !phase.isRunning else { return }
        output = ""
        phase = .authenticating

        let command = [
            executableCommand,
            "--log-level", "info",
            "--domain", domain,
            "--username", appleID.shellSingleQuoted,
            "--auth-only"
        ].joined(separator: " ")

        await runExpect(script: authScript(command: command, password: password))
    }

    func submitMFACode(_ code: String) {
        guard phase == .waitingForCode else { return }
        let sanitized = code.filter(\.isNumber)
        stdin?.fileHandleForWriting.write("\(sanitized)\n".data(using: .utf8) ?? Data())
        phase = .authenticating
        append("已提交验证码。")
    }

    func download(
        appleID: String,
        password: String,
        domain: String,
        directory: String,
        options: MediaOptions
    ) async {
        guard !phase.isRunning else { return }
        output = ""
        phase = .downloading

        var args = [
            executableCommand,
            "--log-level", "info",
            "--domain", domain,
            "--username", appleID.shellSingleQuoted,
            "--directory", directory.shellSingleQuoted
        ]

        if !password.isEmpty {
            args += ["--password-provider", "parameter", "--password", password.shellSingleQuoted]
        }
        if let recent = options.downloadAmount.recentValue {
            args += ["--recent", "\(recent)"]
        }
        if options.skipVideos {
            args.append("--skip-videos")
        }
        if options.skipLivePhotos {
            args.append("--skip-live-photos")
        }

        await runShell(command: args.joined(separator: " "))
    }

    func cancel() {
        process?.terminate()
        process = nil
        stdin = nil
        phase = .idle
        append("已取消。")
    }

    private var executableCommand: String {
        if FileManager.default.isExecutableFile(atPath: toolPath) {
            return toolPath.shellSingleQuoted
        }
        if let external = resolveExternalTool() {
            return external.shellSingleQuoted
        }
        return "icloudpd"
    }

    private var toolPath: String {
        Bundle.main.path(forResource: "icloudpd", ofType: nil, inDirectory: "Tools")
            ?? "\(Bundle.main.bundlePath)/Contents/Resources/Tools/icloudpd"
    }

    private func resolveExternalTool() -> String? {
        ["/opt/homebrew/bin/icloudpd", "/usr/local/bin/icloudpd", "/usr/bin/icloudpd"]
            .first { FileManager.default.isExecutableFile(atPath: $0) }
    }

    private func authScript(command: String, password: String) -> String {
        """
        set timeout 240
        log_user 1
        spawn /bin/zsh -lc \(command.tclEscaped)
        expect {
            -re "iCloud Password.*:" {
                send "\(password.tclEscaped)\\r"
                exp_continue
            }
            -re "two-factor authentication code.*:" {
                gets stdin mfaCode
                send "$mfaCode\\r"
                exp_continue
            }
            -re "Please enter two-factor authentication code.*:" {
                gets stdin mfaCode
                send "$mfaCode\\r"
                exp_continue
            }
            eof
        }
        catch wait result
        exit [lindex $result 3]
        """
    }

    private func runExpect(script: String) async {
        await runProcess(executable: "/usr/bin/expect", arguments: [], standardInput: script.data(using: .utf8))
    }

    private func runShell(command: String) async {
        await runProcess(executable: "/bin/zsh", arguments: ["-lc", command], standardInput: nil)
    }

    private func runProcess(executable: String, arguments: [String], standardInput: Data?) async {
        await withCheckedContinuation { continuation in
            let process = Process()
            let stdout = Pipe()
            let stdin = Pipe()

            process.executableURL = URL(fileURLWithPath: executable)
            process.arguments = arguments
            process.standardOutput = stdout
            process.standardError = stdout
            process.standardInput = stdin

            stdout.fileHandleForReading.readabilityHandler = { [weak self] handle in
                let data = handle.availableData
                guard !data.isEmpty, let chunk = String(data: data, encoding: .utf8) else { return }
                Task { @MainActor in
                    self?.append(chunk)
                    if chunk.localizedCaseInsensitiveContains("authentication completed successfully") {
                        self?.phase = .succeeded
                        return
                    }
                    if chunk.localizedCaseInsensitiveContains("all photos and videos have been downloaded")
                        || chunk.localizedCaseInsensitiveContains("all photos have been downloaded") {
                        self?.phase = .succeeded
                        return
                    }
                    if chunk.localizedCaseInsensitiveContains("two-factor authentication is required") {
                        self?.phase = .waitingForCode
                    }
                }
            }

            process.terminationHandler = { [weak self] process in
                stdout.fileHandleForReading.readabilityHandler = nil
                Task { @MainActor in
                    if self?.phase == .succeeded {
                        self?.phase = .succeeded
                    } else if process.terminationStatus == 0 {
                        self?.phase = .succeeded
                    } else {
                        self?.phase = .failed("命令退出码：\(process.terminationStatus)")
                    }
                    self?.process = nil
                    self?.stdin = nil
                    continuation.resume()
                }
            }

            do {
                self.process = process
                self.stdin = stdin
                try process.run()
                if let standardInput {
                    stdin.fileHandleForWriting.write(standardInput)
                }
            } catch {
                phase = .failed(error.localizedDescription)
                continuation.resume()
            }
        }
    }

    private func append(_ text: String) {
        output += text
        if !output.hasSuffix("\n") {
            output += "\n"
        }
    }
}
