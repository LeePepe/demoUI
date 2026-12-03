import Foundation
import SwiftUI

#if canImport(StrataShowcase)
import StrataShowcase
#endif

#if os(macOS)
import AppKit
import Darwin
#if canImport(PreviewHostKit)
import PreviewHostKit
#endif
#endif

enum DemoUIMode: String, CaseIterable, Identifiable {
    case previewHost
    case strataShowcase

    var id: String { rawValue }

    var title: String {
        switch self {
        case .previewHost: "Preview Host"
        case .strataShowcase: "Strata Showcase"
        }
    }
}

@main
struct StrataShowcaseApp: App {
    private let exportDirectory: URL?
    private let previewHostExportDirectory: URL?
    private let launchConfiguration: StrataShowcaseConfiguration?
    private let launchError: String?

    init() {
        do {
            launchConfiguration = try StrataShowcaseConfiguration()
            launchError = nil
        } catch {
            launchConfiguration = nil
            launchError = String(describing: error)
        }
        if let index = CommandLine.arguments.firstIndex(of: "--export-screenshots"),
           CommandLine.arguments.indices.contains(index + 1) {
            exportDirectory = URL(fileURLWithPath: CommandLine.arguments[index + 1], isDirectory: true)
        } else {
            exportDirectory = nil
        }
        if let index = CommandLine.arguments.firstIndex(of: "--export-preview-host"),
           CommandLine.arguments.indices.contains(index + 1) {
            previewHostExportDirectory = URL(fileURLWithPath: CommandLine.arguments[index + 1], isDirectory: true)
        } else {
            previewHostExportDirectory = nil
        }
    }

    var body: some Scene {
        WindowGroup {
            if let previewHostExportDirectory {
                Color.clear
                    .task {
                        await exportPreviewHost(to: previewHostExportDirectory)
                    }
            } else if let exportDirectory {
                Color.clear
                    .task {
                        await exportScreenshots(to: exportDirectory)
                    }
            } else if let launchConfiguration {
                DemoUIRootView(configuration: launchConfiguration)
            } else {
                Text(launchError ?? "Unable to resolve showcase configuration.")
                    .padding()
            }
        }
        #if os(macOS)
        .defaultSize(width: 1200, height: 860)
        #endif
    }

    @MainActor
    private func exportPreviewHost(to directory: URL) async {
        #if os(macOS) && canImport(PreviewHostKit)
        do {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            let receiptURL = directory.appendingPathComponent("preview-host-receipt.json")
            let receiptWriter = PreviewSelectionReceiptWriter(fileURL: receiptURL)
            try receiptWriter.updateHostEnvironment(
                speedMultiplier: .x1_0,
                appearance: "dark",
                allExpanded: true
            )

            let exports = [
                (name: "preview-host", entryID: "financial"),
                (name: "preview-host-strata", entryID: "strata")
            ]
            for export in exports {
                let content = DemoUIPreviewHostView(
                    rendersWithoutScrollView: true,
                    initialSelectedEntryID: export.entryID,
                    receiptFileURL: receiptURL
                )
                .frame(width: 1_720, height: 1_080, alignment: .topLeading)
                let renderer = ImageRenderer(content: content)
                renderer.scale = 2
                renderer.proposedSize = ProposedViewSize(width: 1_720, height: 1_080)
                guard let image = renderer.nsImage,
                      let tiff = image.tiffRepresentation,
                      let bitmap = NSBitmapImageRep(data: tiff),
                      let png = bitmap.representation(using: .png, properties: [:]) else {
                    throw ScreenshotExportError.renderingFailed(export.name)
                }
                try png.write(to: directory.appendingPathComponent("\(export.name).png"))
            }
            exit(0)
        } catch {
            fputs("Preview host export failed: \(error)\n", stderr)
            exit(1)
        }
        #else
        fputs("Preview host export requires macOS and PreviewHostKit.\n", stderr)
        exit(1)
        #endif
    }

    @MainActor
    private func exportScreenshots(to directory: URL) async {
        #if os(macOS)
        do {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            let screenshots: [(String, StrataShowcaseConfiguration, CGSize, Bool)] = [
                ("mobile-overview-blue-light", try StrataShowcaseConfiguration(
                    brand: .blue, appearance: .light, surfaceStyle: .solid, section: .overview
                ), CGSize(width: 393, height: 2600), false),
                ("mobile-overview-purple-dark", try StrataShowcaseConfiguration(
                    brand: .purple, appearance: .dark, surfaceStyle: .glass, section: .overview
                ), CGSize(width: 393, height: 2600), true),
                ("mobile-workout-blue-light", try StrataShowcaseConfiguration(
                    brand: .blue, appearance: .light, surfaceStyle: .glass, section: .workout
                ), CGSize(width: 393, height: 852), false),
                ("mobile-picker-purple-dark", try StrataShowcaseConfiguration(
                    brand: .purple, appearance: .dark, surfaceStyle: .glass, section: .picker
                ), CGSize(width: 393, height: 852), false),
                ("showcase-overview-blue-light", try StrataShowcaseConfiguration(
                    brand: .blue, appearance: .light, surfaceStyle: .solid, section: .overview
                ), CGSize(width: 1200, height: 860), false),
                ("showcase-overview-blue-dark", try StrataShowcaseConfiguration(
                    brand: .blue, appearance: .dark, surfaceStyle: .solid, section: .overview
                ), CGSize(width: 1200, height: 860), false),
                ("showcase-workout-blue-light", try StrataShowcaseConfiguration(
                    brand: .blue, appearance: .light, surfaceStyle: .glass, section: .workout
                ), CGSize(width: 1200, height: 860), false),
                ("showcase-picker-purple-dark", try StrataShowcaseConfiguration(
                    brand: .purple, appearance: .dark, surfaceStyle: .glass, section: .picker
                ), CGSize(width: 1200, height: 860), false)
            ]
            for (name, configuration, size, inspectorExpanded) in screenshots {
                let content = StrataShowcaseRootView(
                    configuration: configuration,
                    rendersWithoutScrollView: true,
                    initialInspectorExpanded: inspectorExpanded,
                    renderWidth: size.width
                )
                let capturesFullOverview = configuration.section == .overview && size.width == 393
                let capture = Group {
                    if capturesFullOverview {
                        content
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(width: size.width)
                            .frame(minHeight: size.height, alignment: .top)
                    } else {
                        content
                            .frame(width: size.width, height: size.height, alignment: .top)
                            .clipped()
                    }
                }
                let renderer = ImageRenderer(content: capture)
                renderer.scale = 2
                guard let image = renderer.nsImage,
                      let tiff = image.tiffRepresentation,
                      let bitmap = NSBitmapImageRep(data: tiff),
                      let png = bitmap.representation(using: .png, properties: [:]) else {
                    throw ScreenshotExportError.renderingFailed(name)
                }
                try png.write(to: directory.appendingPathComponent("\(name).png"))
            }
            exit(0)
        } catch {
            fputs("Screenshot export failed: \(error)\n", stderr)
            exit(1)
        }
        #else
        fputs("Screenshot export is supported on macOS only.\n", stderr)
        exit(1)
        #endif
    }
}

private enum ScreenshotExportError: Error, CustomStringConvertible {
    case renderingFailed(String)

    var description: String {
        switch self {
        case .renderingFailed(let name):
            "Unable to render \(name)"
        }
    }
}
