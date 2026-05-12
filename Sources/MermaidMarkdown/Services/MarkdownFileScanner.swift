import Foundation

enum MarkdownFileScanner {
    static func scan(rootURL: URL) throws -> [MarkdownFile] {
        let keys: [URLResourceKey] = [
            .contentModificationDateKey,
            .isDirectoryKey,
            .isHiddenKey,
            .isRegularFileKey
        ]

        guard let enumerator = FileManager.default.enumerator(
            at: rootURL,
            includingPropertiesForKeys: keys,
            options: [.skipsPackageDescendants]
        ) else {
            return []
        }

        var files: [MarkdownFile] = []

        for case let url as URL in enumerator {
            let values = try url.resourceValues(forKeys: Set(keys))

            if values.isHidden == true || url.lastPathComponent.hasPrefix(".") {
                if values.isDirectory == true {
                    enumerator.skipDescendants()
                }
                continue
            }

            guard values.isRegularFile == true,
                  url.pathExtension.lowercased() == "md" else {
                continue
            }

            files.append(MarkdownFile(
                url: url,
                rootURL: rootURL,
                modifiedAt: values.contentModificationDate
            ))
        }

        return files.sorted {
            $0.relativePath.localizedStandardCompare($1.relativePath) == .orderedAscending
        }
    }
}
