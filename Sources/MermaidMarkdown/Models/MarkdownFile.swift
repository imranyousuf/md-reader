import Foundation

struct MarkdownFile: Identifiable, Hashable {
    let id: URL
    let url: URL
    let rootURL: URL
    let relativePath: String
    let modifiedAt: Date?

    init(url: URL, rootURL: URL, modifiedAt: Date?) {
        let standardizedURL = url.standardizedFileURL
        let standardizedRoot = rootURL.standardizedFileURL

        self.id = standardizedURL
        self.url = standardizedURL
        self.rootURL = standardizedRoot
        self.relativePath = Self.relativePath(for: standardizedURL, rootURL: standardizedRoot)
        self.modifiedAt = modifiedAt
    }

    var displayName: String {
        url.lastPathComponent
    }

    var folderPath: String? {
        let parent = (relativePath as NSString).deletingLastPathComponent
        return parent.isEmpty || parent == "." ? nil : parent
    }

    private static func relativePath(for url: URL, rootURL: URL) -> String {
        let rootPath = rootURL.path
        let filePath = url.path

        guard filePath.hasPrefix(rootPath + "/") else {
            return url.lastPathComponent
        }

        return String(filePath.dropFirst(rootPath.count + 1))
    }
}
