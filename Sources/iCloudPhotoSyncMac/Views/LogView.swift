import SwiftUI

struct LogView: View {
    @EnvironmentObject private var syncService: ICloudPDService

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("日志")
                    .font(.title2.weight(.semibold))
                Spacer()
                Button("清空") {
                    syncService.output = ""
                }
                .disabled(syncService.output.isEmpty || syncService.phase.isRunning)
            }

            LogPanel()
        }
        .padding(20)
        .navigationTitle("日志")
    }
}
