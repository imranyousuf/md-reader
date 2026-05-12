# MermaidMarkdown

MermaidMarkdown is a native macOS SwiftUI app for editing Markdown workspaces and previewing Mermaid diagrams. Open a folder, pick `.md` files from the sidebar, and switch between files without losing edits. The preview renders Markdown through WebKit with bundled `marked`, `DOMPurify`, and `mermaid` assets.

## Reader Features

- Light, dark, and system appearance modes, remembered between launches.
- Preview-only, source-only, and split editing modes, remembered between launches.
- Sidebar workspace browsing for Markdown files only.
- Same-folder Markdown links open the target file in the workspace.
- Reader font controls, document search, Mermaid rendering, and WebKit preview zoom.

## Run

```bash
./script/build_and_run.sh
```

The Codex app Run action is wired to the same script through `.codex/environments/environment.toml`.

## Verify Preview

```bash
./script/verify_preview.sh
```

The verification script launches a real `WKWebView`, renders a Mermaid Markdown fence, and confirms the result contains an SVG.

## Mermaid Support

Use standard Mermaid fences inside Markdown:

````markdown
```mermaid
flowchart TD
    A[Markdown] --> B[Mermaid SVG]
```
````

Bare `.mmd` files are also visualized by wrapping diagram-looking content in a Mermaid preview block at render time.

## Package a DMG

For a local ad-hoc signed test DMG:

```bash
./script/package_dmg.sh
```

For a Developer ID signed and notarized DMG:

```bash
BUNDLE_ID=com.yourcompany.MermaidMarkdown \
SIGN_IDENTITY="Developer ID Application: Your Company (TEAMID)" \
APPLE_ID="you@example.com" \
TEAM_ID="TEAMID" \
APP_SPECIFIC_PASSWORD="xxxx-xxxx-xxxx-xxxx" \
NOTARIZE=1 \
./script/package_dmg.sh
```

The script writes `dist/release/MermaidMarkdown-1.0.dmg`. Use a real reverse-DNS bundle identifier before shipping.
