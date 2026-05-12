import Foundation

@main
enum WorkspaceStoreSmokeMain {
    @MainActor
    static func main() throws {
        let rootURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("MermaidMarkdownStoreSmoke-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: rootURL, withIntermediateDirectories: true)

        let firstURL = rootURL.appendingPathComponent("01-intro.md")
        let secondURL = rootURL.appendingPathComponent("02-chapter.md")
        let ignoredURL = rootURL.appendingPathComponent("scratch.txt")

        try "# Intro\nGift flow overview\n".write(to: firstURL, atomically: true, encoding: .utf8)
        try "# Chapter\nPayment ledger docs\nPurchase reconciliation\n".write(to: secondURL, atomically: true, encoding: .utf8)
        try "Ignore me\n".write(to: ignoredURL, atomically: true, encoding: .utf8)

        defer {
            try? FileManager.default.removeItem(at: rootURL)
        }

        let store = WorkspaceStore()
        store.openFolder(rootURL)

        guard store.files.map(\.displayName) == ["01-intro.md", "02-chapter.md"] else {
            fputs("Store did not load the expected .md files: \(store.files.map(\.displayName))\n", stderr)
            exit(1)
        }

        guard store.selectedFile?.url == firstURL.standardizedFileURL,
              store.editorText.contains("# Intro") else {
            fputs("Store did not select and load the first markdown file\n", stderr)
            exit(1)
        }

        guard !store.canSelectPreviousFile,
              store.canSelectNextFile else {
            fputs("Store reported incorrect initial previous/next state\n", stderr)
            exit(1)
        }

        store.searchText = "pay led"
        guard store.visibleFiles.map(\.displayName) == ["02-chapter.md"],
              store.visibleSearchResults.first?.isContentMatch == true else {
            fputs("Store did not find a Markdown file by partial content terms\n", stderr)
            exit(1)
        }

        store.searchScope = .files
        guard store.visibleFiles.isEmpty else {
            fputs("Store file-only search returned a body-content match\n", stderr)
            exit(1)
        }

        store.searchText = "02-chapt"
        guard store.visibleFiles.map(\.displayName) == ["02-chapter.md"],
              store.visibleSearchResults.first?.isContentMatch == false else {
            fputs("Store did not find a Markdown file by partial file name\n", stderr)
            exit(1)
        }

        store.searchScope = .contents
        guard store.visibleFiles.isEmpty else {
            fputs("Store content-only search returned a file-name match\n", stderr)
            exit(1)
        }

        store.searchText = "pay led"
        guard store.visibleFiles.map(\.displayName) == ["02-chapter.md"],
              store.visibleSearchResults.first?.isContentMatch == true else {
            fputs("Store content-only search did not return the body match\n", stderr)
            exit(1)
        }

        store.searchScope = .all
        store.searchText = "gift"
        guard store.visibleFiles.map(\.displayName) == ["01-intro.md"] else {
            fputs("Store did not find a Markdown file by body text\n", stderr)
            exit(1)
        }

        store.searchText = "missing"
        guard store.visibleFiles.isEmpty else {
            fputs("Store returned files for a missing search term\n", stderr)
            exit(1)
        }

        store.searchText = ""

        store.selectNextFile()
        guard store.selectedFile?.url == secondURL.standardizedFileURL else {
            fputs("Store next-file navigation did not select the second markdown file\n", stderr)
            exit(1)
        }

        store.selectPreviousFile()
        guard store.selectedFile?.url == firstURL.standardizedFileURL else {
            fputs("Store previous-file navigation did not select the first markdown file\n", stderr)
            exit(1)
        }

        store.selectFile(id: secondURL.standardizedFileURL)
        guard store.selectedFile?.url == secondURL.standardizedFileURL,
              store.editorText.contains("# Chapter") else {
            fputs("Store did not switch to the second markdown file\n", stderr)
            exit(1)
        }

        store.selectFile(id: firstURL.standardizedFileURL)

        var linkedFileComponents = URLComponents(url: secondURL.standardizedFileURL, resolvingAgainstBaseURL: true)!
        linkedFileComponents.fragment = "chapter"

        guard let linkedFileURL = linkedFileComponents.url,
              store.selectFile(url: linkedFileURL),
              store.selectedFile?.url == secondURL.standardizedFileURL else {
            fputs("Store did not resolve a local markdown link to the linked sidebar file\n", stderr)
            exit(1)
        }

        store.updateEditorText("# Changed\nRefund hooks\n")
        store.searchText = "refund"
        guard store.visibleFiles.map(\.displayName) == ["02-chapter.md"] else {
            fputs("Store did not update sidebar content search from unsaved editor text\n", stderr)
            exit(1)
        }
        store.searchText = ""
        store.saveSelectedFile()

        let savedText = try String(contentsOf: secondURL, encoding: .utf8)
        guard savedText == "# Changed\nRefund hooks\n" else {
            fputs("Store did not save edits to the selected markdown file\n", stderr)
            exit(1)
        }

        let ignoredText = try String(contentsOf: ignoredURL, encoding: .utf8)
        guard ignoredText == "Ignore me\n" else {
            fputs("Store changed a non-markdown file unexpectedly\n", stderr)
            exit(1)
        }

        print("Workspace store smoke test passed: open, switch, local links, and save all work")
    }
}
