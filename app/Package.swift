// swift-tools-version: 6.0
import Foundation
import PackageDescription

let packageDirectory = URL(fileURLWithPath: #filePath).deletingLastPathComponent()

func firstPackagePath(
    candidates: [String],
    requiredFile: String
) -> URL? {
    candidates
        .map { packageDirectory.appendingPathComponent($0).standardizedFileURL }
        .first {
            FileManager.default.fileExists(
                atPath: $0.appendingPathComponent(requiredFile).path
            )
        }
}

let sharedSwiftKitsPath = firstPackagePath(
    candidates: [
        "../../wave5-ssk-preview-catalog",
        "../../../shared-swift-kits",
        "../../shared-swift-kits"
    ],
    requiredFile: "Sources/PreviewHostKit/PreviewCatalog.swift"
)
let financialPath = firstPackagePath(
    candidates: [
        "../../wave5-fin-preview-catalog/ios",
        "../../../Financial/ios",
        "../../Financial/ios"
    ],
    requiredFile: "Sources/FinPreviewCatalog/FinPreviewCatalogProvider.swift"
)

var dependencies: [Package.Dependency] = [
    .package(
        url: "https://github.com/LeePepe/shared-design-system.git",
        revision: "30112ae881314a525f3ffcb3913a3b02b8d6cbe6"
    )
]
var showcaseDependencies: [Target.Dependency] = [
    .product(name: "Strata", package: "shared-design-system"),
    .product(name: "DesignTokens", package: "shared-design-system")
]
var appDependencies: [Target.Dependency] = ["StrataShowcase"] + showcaseDependencies
var testDependencies: [Target.Dependency] = ["StrataShowcase"] + showcaseDependencies

if let sharedSwiftKitsPath {
    let packageName = sharedSwiftKitsPath.lastPathComponent
    dependencies.append(.package(path: sharedSwiftKitsPath.path))
    let previewHostProduct = Target.Dependency.product(
        name: "PreviewHostKit",
        package: packageName
    )
    showcaseDependencies.append(previewHostProduct)
    appDependencies.append(previewHostProduct)
    testDependencies.append(previewHostProduct)
}

if sharedSwiftKitsPath != nil, let financialPath {
    let packageName = financialPath.lastPathComponent
    dependencies.append(.package(path: financialPath.path))
    let financialProduct = Target.Dependency.product(
        name: "FinPreviewCatalog",
        package: packageName
    )
    showcaseDependencies.append(financialProduct)
    appDependencies.append(financialProduct)
    testDependencies.append(financialProduct)
}

let package = Package(
    name: "StrataShowcase",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "StrataShowcase", targets: ["StrataShowcase"]),
        .executable(name: "StrataShowcaseApp", targets: ["StrataShowcaseApp"])
    ],
    dependencies: dependencies,
    targets: [
        .target(name: "StrataShowcase", dependencies: showcaseDependencies),
        .executableTarget(name: "StrataShowcaseApp", dependencies: appDependencies),
        .testTarget(name: "StrataShowcaseTests", dependencies: testDependencies)
    ]
)
