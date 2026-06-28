import SwiftUI

struct LogPanel: View {
    @EnvironmentObject private var syncService: ICloudPDService

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                Text(syncService.output.isEmpty ? "执行输出会显示在这里。" : syncService.output)
                    .font(.system(.body, design: .monospaced))
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                    .id("log-bottom")
            }
            .background(.regularMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .onChange(of: syncService.output) {
                proxy.scrollTo("log-bottom", anchor: .bottom)
            }
        }
        .frame(minHeight: 220)
    }
}
