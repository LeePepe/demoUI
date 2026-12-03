import SwiftUI
import StrataShowcase

struct DemoUIRootView: View {
    let configuration: StrataShowcaseConfiguration
    #if canImport(PreviewHostKit)
    @State private var mode: DemoUIMode = .previewHost
    #else
    @State private var mode: DemoUIMode = .strataShowcase
    #endif

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                ForEach(DemoUIMode.allCases) { candidate in
                    let isSelected = mode == candidate
                    Button(action: { mode = candidate }) {
                        Text(candidate.title)
                            .font(.subheadline.weight(isSelected ? .bold : .medium))
                            .foregroundStyle(isSelected ? .white : .primary)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 7)
                            .background(
                                isSelected ? Color.accentColor : Color.primary.opacity(0.08),
                                in: Capsule()
                            )
                    }
                    .buttonStyle(.plain)
                }
                Spacer()
            }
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
