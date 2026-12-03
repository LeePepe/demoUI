#if canImport(PreviewHostKit)
import PreviewHostKit
import SwiftUI
#if canImport(FinPreviewCatalog)
import FinPreviewCatalog
#endif

/// The Strata component showcase exposed through the shared native preview host.
public struct StrataPreviewCatalogProvider: PreviewCatalogProvider, Sendable {
    public static let allProviders = [StrataPreviewCatalogProvider()]

    public let id = "strata"
    public let title = "Strata Showcase"
    public let platform: PreviewCatalogPlatform = .universal

    public init() {}

    @MainActor
    @ViewBuilder
    public var makeView: some View {
        if let configuration = try? StrataShowcaseConfiguration(
            appearance: .light,
            surfaceStyle: .solid,
            section: .overview
        ) {
            StrataShowcaseRootView(
                configuration: configuration,
                rendersWithoutScrollView: true,
                renderWidth: 390
            )
        } else {
            Text("Unable to resolve the Strata preview configuration.")
                .padding()
        }
    }
}

/// The default preview registry mounted by the standalone DemoUI preview host.
@MainActor
public enum DemoUIPreviewHostCatalog {
    public static var defaultEntries: [AnyPreviewCatalogEntry] {
        var entries = StrataPreviewCatalogProvider.allProviders.map {
            AnyPreviewCatalogEntry($0)
        }
        #if canImport(FinPreviewCatalog)
        entries.append(contentsOf: FinPreviewCatalogProvider.allProviders.map {
            AnyPreviewCatalogEntry($0)
        })
        #endif
        return entries
    }
}
#endif
