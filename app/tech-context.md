---
layer: ShowcaseApp
owns: ["app/**"]
depends_on: []
gate:
  test: swift test --package-path app
red_lines:
  - Consume Strata and DesignTokens only from the pinned shared-design-system package; never copy palettes or invent local token tables.
  - Theme is explicit on every Strata component call; propagate DesignTokens errors unchanged.
  - No business backend, user account, or private credential in the showcase app.
---

# Native Strata Showcase App (`ShowcaseApp`)

## Responsibility and interfaces

`ShowcaseApp` (`app/Package.swift` and `app/project.yml`) is the native SwiftUI
component workbench for `shared-design-system` (`Strata` and `DesignTokens`).
It provides `StrataShowcase` (reusable SwiftUI catalog views and state models)
and `StrataShowcaseApp` (native macOS/iOS host executable and screenshot exporter).

When adjacent sibling checkouts are available, `Package.swift` discovers
`PreviewHostKit` and `FinPreviewCatalog` from validated relative candidates.
`DemoUIPreviewHostCatalog` registers the Strata and Financial providers, while
`DemoUIPreviewHostView` mounts them in the shared 4-Up host with speed,
appearance, expansion, and SELECT / STAR / NOTES receipt controls. Missing
private sibling checkouts leave the pinned Strata-only package resolvable.

## Verification

`scripts/verify` runs `swift test --package-path app`, which compiles and tests
all showcase sections, state transitions, preview-host controls, and 5-brand x
Light/Dark theme resolutions against the pinned `shared-design-system` revision.
On macOS, `swift run --package-path app StrataShowcaseApp --export-preview-host
<directory>` exports `preview-host.png` and its local receipt alongside the
existing `--export-screenshots` behavior.
