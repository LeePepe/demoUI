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

    public init(
        entries: [AnyPreviewCatalogEntry] = DemoUIPreviewHostCatalog.defaultEntries,
        receiptFileURL: URL? = nil
    ) {
        self.entries = entries
        _controller = StateObject(
            wrappedValue: FourUpPreviewHostController(receiptFileURL: receiptFileURL)
        )
        _selectedEntryID = State(initialValue: entries.first?.id ?? "")
    }

    public var body: some View {
        VStack(spacing: 0) {
            catalogSwitcher
            FourUpPreviewHostView(
                controller: controller,
                boardTitle: "DemoUI Native Preview Host",
                boardSubtitle: "PreviewHostKit · Strata + Financial · 4 × 390×844 · 120Hz"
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
            Picker("Preview Catalog", selection: $selectedEntryID) {
                ForEach(entries) { entry in
                    Text("\(entry.title) · \(entry.platform.label)")
                        .tag(entry.id)
                }
            }
            .pickerStyle(.segmented)
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(.regularMaterial)
    }
}
#endif
