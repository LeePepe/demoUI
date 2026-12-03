---
layer: _root
support:
  - patterns: ["AGENTS.md", "CLAUDE.md", "README.md", "docs/repository-guide.md", "docs/development.md"]
    reason: repository entry points and protected development/reviewer rules; contract audit and content review
  - patterns: ["scripts/sync-strata.py"]
    reason: shared-design-system pin synchronization and local live-link support
  - patterns: [".github/**", ".githooks/pre-push", "scripts/verify"]
    reason: governance wiring; contract audit, workflow lint, shell syntax and actual hook verification
  - patterns: ["config/Signing.example.xcconfig", "fastlane/**", "scripts/testflight-gate.py"]
    reason: TestFlight signing examples, Fastlane release lane and release decision gate
  - patterns: [".gitignore"]
    reason: cache and local-artifact exclusions; contract audit and diff review
red_lines:
  - Preserve the historical prototype and all design evidence.
  - ShowcaseApp consumes Strata and DesignTokens one-way from the pinned shared-design-system package; Prototype never imports ShowcaseApp.
---

# demoUI architecture

| Layer | Responsibility | tech-context | depends_on |
| --- | --- | --- | --- |
| Prototype | Historical browser theme workbench and its design evidence | `prototype/tech-context.md` | (none) |
| ShowcaseApp | Native SwiftUI Strata showcase and optional PreviewHostKit/FinPreviewCatalog host | `app/tech-context.md` | (none) |

The root map itself is excluded by the resolver. Support entries are explicit
non-layer material with the checks named above. The verify script is support
wiring, not a hidden source directory. Prototype remains the historical browser
workbench and design evidence. ShowcaseApp owns `app/**`, provides the native
SwiftUI Strata showcase and standalone preview host, and consumes
`LeePepe/shared-design-system` one-way through its pinned `Strata` and
`DesignTokens` products. Optional `PreviewHostKit` and `FinPreviewCatalog`
dependencies are discovered only from validated relative sibling paths and are
absent from the committed lockfile.

The historical browser layer imports only its local token module. It does not
consume the Swift package, and its palettes are not production token authority.
The unified shared-design-system package remains external to this repository.

Layer ownership is authoritative here and in the listed leaf; PR kinds and
review responsibilities are in [development](../development.md#pr-kinds).
