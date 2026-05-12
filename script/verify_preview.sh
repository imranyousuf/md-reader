#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SMOKE_BINARY="/tmp/mm_webkit_smoke"
RESOURCE_BUNDLE="/tmp/MermaidMarkdown_MermaidMarkdown.bundle"

cd "$ROOT_DIR"

rm -rf "$RESOURCE_BUNDLE"
mkdir -p "$RESOURCE_BUNDLE"
cp "$ROOT_DIR"/Sources/MermaidMarkdown/Resources/Vendor/*.js "$RESOURCE_BUNDLE/"

swiftc -parse-as-library \
  "$ROOT_DIR/script/webkit_smoke_test.swift" \
  "$ROOT_DIR/Sources/MermaidMarkdown/Models/ReaderThemeMode.swift" \
  "$ROOT_DIR/Sources/MermaidMarkdown/Services/PreviewHTMLBuilder.swift" \
  -o "$SMOKE_BINARY" \
  -framework AppKit \
  -framework SwiftUI \
  -framework WebKit

"$SMOKE_BINARY"
