#if canImport(PreviewHostKit)
import Foundation
import PreviewHostKit
import SwiftUI

/// The top-level catalog switcher used by the standalone native preview host.
@MainActor
public struct DemoUIPreviewHostView: View {
    @StateObject private var controller: FourUpPreviewHostController
    @State private var selectedEntryID: String
    private let entries: [AnyPreviewCatalogEntry]
    private let rendersWithoutScrollView: Bool

    public init(
        entries: [AnyPreviewCatalogEntry] = DemoUIPreviewHostCatalog.defaultEntries,
        rendersWithoutScrollView: Bool = false,
        initialSelectedEntryID: String? = nil,
        receiptFileURL: URL? = nil
    ) {
        self.entries = entries
        self.rendersWithoutScrollView = rendersWithoutScrollView
        _controller = StateObject(
            wrappedValue: FourUpPreviewHostController(receiptFileURL: receiptFileURL)
        )
        _selectedEntryID = State(
            initialValue: initialSelectedEntryID ?? entries.first?.id ?? ""
        )
    }

    public var body: some View {
        VStack(spacing: 0) {
            catalogSwitcher
            FourUpPreviewHostView(
                controller: controller,
                boardTitle: "DemoUI Native Preview Host",
                boardSubtitle: "PreviewHostKit · Strata + Financial · 4 × 390×844 · 120Hz",
                rendersWithoutScrollView: rendersWithoutScrollView
            ) { _ in
                selectedEntry?.makeView() ?? AnyView(Text("No preview catalog entry is available."))
            }
        }
        .background(Color.primary.opacity(0.03).ignoresSafeArea())
    }

    private var selectedEntry: AnyPreviewCatalogEntry? {
        entries.first { $0.id == selectedEntryID } ?? entries.first
    }

    private var catalogSwitcher: some View {
        HStack(spacing: 12) {
            Label("Preview Catalog", systemImage: "square.grid.2x2")
                .font(.headline)

            ForEach(entries) { entry in
                let isSelected = selectedEntryID == entry.id
                Button(action: { selectedEntryID = entry.id }) {
                    Text("\(entry.title) · \(entry.platform.label)")
                        .font(.subheadline.weight(isSelected ? .bold : .medium))
                        .foregroundStyle(isSelected ? .white : .primary)
                        .padding(.horizontal, 12)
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
        .background(.regularMaterial)
    }
}
#endif
