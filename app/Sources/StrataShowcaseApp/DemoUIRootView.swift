import SwiftUI
import StrataShowcase

struct DemoUIRootView: View {
    let configuration: StrataShowcaseConfiguration
    @State private var mode: DemoUIMode = .previewHost

    var body: some View {
        VStack(spacing: 0) {
            Picker("Mode", selection: $mode) {
                ForEach(DemoUIMode.allCases) { mode in
                    Text(mode.title).tag(mode)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 20)
            .padding(.vertical, 12)

            Group {
                if mode == .previewHost {
                    #if canImport(PreviewHostKit)
                    DemoUIPreviewHostView()
                    #else
                    ContentUnavailableView(
                        "Preview Host Unavailable",
                        systemImage: "shippingbox",
                        description: Text("PreviewHostKit is not present in this checkout.")
                    )
                    #endif
                } else {
                    StrataShowcaseRootView(configuration: configuration)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}
