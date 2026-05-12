import Foundation

@main
enum WorkspaceSmokeMain {
    static func main() throws {
        let rootURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("MermaidMarkdownWorkspaceSmoke-\(UUID().uuidString)", isDirectory: true)
        let docsURL = rootURL.appendingPathComponent("docs", isDirectory: true)
        let hiddenURL = rootURL.appendingPathComponent(".hidden", isDirectory: true)

        try FileManager.default.createDirectory(at: docsURL, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: hiddenURL, withIntermediateDirectories: true)

        try "# Chapter\n".write(to: rootURL.appendingPathComponent("chapter.md"), atomically: true, encoding: .utf8)
        try "# Intro\n".write(to: docsURL.appendingPathComponent("intro.md"), atomically: true, encoding: .utf8)
        try "Nope\n".write(to: rootURL.appendingPathComponent("notes.txt"), atomically: true, encoding: .utf8)
        try "# Hidden\n".write(to: hiddenURL.appendingPathComponent("secret.md"), atomically: true, encoding: .utf8)

        defer {
            try? FileManager.default.removeItem(at: rootURL)
        }

        let files = try MarkdownFileScanner.scan(rootURL: rootURL)
        let paths = files.map(\.relativePath)
        let expected = ["chapter.md", "docs/intro.md"]

        guard paths == expected else {
            fputs("Expected \(expected), got \(paths)\n", stderr)
            exit(1)
        }

        print("Workspace smoke test passed: scanner listed .md files only")
    }
}
