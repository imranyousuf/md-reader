#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SMOKE_BINARY="/tmp/mm_workspace_smoke"
STORE_SMOKE_BINARY="/tmp/mm_workspace_store_smoke"

cd "$ROOT_DIR"

swiftc -parse-as-library \
  "$ROOT_DIR/Sources/MermaidMarkdown/Models/MarkdownFile.swift" \
  "$ROOT_DIR/Sources/MermaidMarkdown/Services/MarkdownFileScanner.swift" \
  "$ROOT_DIR/script/workspace_smoke_test.swift" \
  -o "$SMOKE_BINARY"

"$SMOKE_BINARY"

swiftc -parse-as-library \
  "$ROOT_DIR/Sources/MermaidMarkdown/Models/MarkdownFile.swift" \
  "$ROOT_DIR/Sources/MermaidMarkdown/Services/FolderPicker.swift" \
  "$ROOT_DIR/Sources/MermaidMarkdown/Services/MarkdownFileScanner.swift" \
  "$ROOT_DIR/Sources/MermaidMarkdown/Stores/WorkspaceStore.swift" \
  "$ROOT_DIR/script/workspace_store_smoke_test.swift" \
  -o "$STORE_SMOKE_BINARY" \
  -framework AppKit

"$STORE_SMOKE_BINARY"
