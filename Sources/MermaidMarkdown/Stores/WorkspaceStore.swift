import Combine
import Foundation

struct WorkspaceSearchResult: Identifiable {
    var id: MarkdownFile.ID { file.id }

    let file: MarkdownFile
    let detail: String?
    let isContentMatch: Bool
}

enum WorkspaceSearchScope: String, CaseIterable, Identifiable {
    case all
    case files
    case contents

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all:
            return "All"
        case .files:
            return "Files"
        case .contents:
            return "Contents"
        }
    }

    var systemImage: String {
        switch self {
        case .all:
            return "line.3.horizontal.decrease.circle"
        case .files:
            return "doc.text"
        case .contents:
            return "text.magnifyingglass"
        }
    }
}

@MainActor
final class WorkspaceStore: ObservableObject {
    @Published private(set) var rootURL: URL?
    @Published private(set) var files: [MarkdownFile] = []
    @Published private(set) var selectedFileID: MarkdownFile.ID?
    @Published private(set) var editorText = ""
    @Published private(set) var isDirty = false
    @Published private(set) var statusText = "No folder open"
    @Published private(set) var lastError: String?
    @Published var searchText = ""
    @Published var searchScope = WorkspaceSearchScope.all
    @Published private var searchIndex: [MarkdownFile.ID: String] = [:]

    private var pendingSaveTask: Task<Void, Never>?

    deinit {
        pendingSaveTask?.cancel()
    }

    var selectedFile: MarkdownFile? {
        guard let selectedFileID else {
            return nil
        }

        return files.first { $0.id == selectedFileID }
    }

    var visibleFiles: [MarkdownFile] {
        visibleSearchResults.map(\.file)
    }

    var visibleSearchResults: [WorkspaceSearchResult] {
        let query = WorkspaceSearchQuery(searchText)

        guard !query.isEmpty else {
            return files.map {
                WorkspaceSearchResult(
                    file: $0,
                    detail: $0.folderPath,
                    isContentMatch: false
                )
            }
        }

        return files.compactMap {
            searchResult(for: $0, query: query)
        }
    }

    var rootDisplayName: String {
        rootURL?.lastPathComponent.isEmpty == false ? rootURL?.lastPathComponent ?? "Workspace" : "Workspace"
    }

    var canSelectPreviousFile: Bool {
        guard let selectedIndex else {
            return false
        }

        return selectedIndex > 0
    }

    var canSelectNextFile: Bool {
        guard let selectedIndex else {
            return false
        }

        return selectedIndex < files.count - 1
    }

    func openFolderFromPanel() {
        guard let folderURL = FolderPicker.chooseFolder() else {
            return
        }

        openFolder(folderURL)
    }

    func openFolder(_ folderURL: URL) {
        saveSelectedFile()
        rootURL = folderURL.standardizedFileURL
        reloadFiles(selectFirstIfNeeded: true)
    }

    func reloadFiles(selectFirstIfNeeded: Bool = false) {
        saveSelectedFile()

        guard let rootURL else {
            files = []
            searchIndex = [:]
            selectedFileID = nil
            editorText = ""
            statusText = "No folder open"
            return
        }

        do {
            files = try MarkdownFileScanner.scan(rootURL: rootURL)
            rebuildSearchIndex()
            lastError = nil

            if let selectedFileID, files.contains(where: { $0.id == selectedFileID }) {
                loadSelectedFile()
            } else if selectFirstIfNeeded || selectedFileID == nil {
                selectedFileID = files.first?.id
                loadSelectedFile()
            }

            statusText = files.isEmpty ? "No .md files" : "\(files.count) .md files"
        } catch {
            searchIndex = [:]
            lastError = error.localizedDescription
            statusText = "Could not scan folder"
        }
    }

    func selectFile(id: MarkdownFile.ID?) {
        guard selectedFileID != id else {
            return
        }

        saveSelectedFile()
        selectedFileID = id
        loadSelectedFile()
    }

    func selectPreviousFile() {
        guard let selectedIndex, selectedIndex > 0 else {
            return
        }

        selectFile(id: files[selectedIndex - 1].id)
    }

    func selectNextFile() {
        guard let selectedIndex, selectedIndex < files.count - 1 else {
            return
        }

        selectFile(id: files[selectedIndex + 1].id)
    }

    @discardableResult
    func selectFile(url: URL) -> Bool {
        let targetURL = url.deletingFragment().standardizedFileURL

        if files.contains(where: { $0.id == targetURL }) {
            selectFile(id: targetURL)
            return true
        }

        reloadFiles()

        if files.contains(where: { $0.id == targetURL }) {
            selectFile(id: targetURL)
            return true
        }

        statusText = "Markdown link not found"
        return false
    }

    func updateEditorText(_ newValue: String) {
        guard editorText != newValue else {
            return
        }

        editorText = newValue
        if let selectedFileID {
            searchIndex[selectedFileID] = newValue
        }
        isDirty = true
        statusText = "Edited"
        scheduleAutoSave()
    }

    func saveSelectedFile() {
        pendingSaveTask?.cancel()
        pendingSaveTask = nil

        guard isDirty, let selectedFile else {
            return
        }

        do {
            try Data(editorText.utf8).write(to: selectedFile.url, options: .atomic)
            searchIndex[selectedFile.id] = editorText
            isDirty = false
            lastError = nil
            statusText = "Saved \(selectedFile.displayName)"
            refreshSelectedFileMetadata()
        } catch {
            lastError = error.localizedDescription
            statusText = "Save failed"
        }
    }

    private func loadSelectedFile() {
        pendingSaveTask?.cancel()
        pendingSaveTask = nil

        guard let selectedFile else {
            editorText = ""
            isDirty = false
            statusText = rootURL == nil ? "No folder open" : "No file selected"
            return
        }

        do {
            editorText = try Self.readMarkdownText(from: selectedFile.url)
            searchIndex[selectedFile.id] = editorText
            isDirty = false
            lastError = nil
            statusText = selectedFile.relativePath
        } catch {
            editorText = ""
            isDirty = false
            lastError = error.localizedDescription
            statusText = "Could not open \(selectedFile.displayName)"
        }
    }

    private func scheduleAutoSave() {
        pendingSaveTask?.cancel()
        pendingSaveTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 450_000_000)
            self?.saveSelectedFile()
        }
    }

    private func refreshSelectedFileMetadata() {
        guard let selectedFileID,
              let selectedIndex = files.firstIndex(where: { $0.id == selectedFileID }) else {
            return
        }

        let modifiedAt = try? files[selectedIndex].url
            .resourceValues(forKeys: [.contentModificationDateKey])
            .contentModificationDate

        files[selectedIndex] = MarkdownFile(
            url: files[selectedIndex].url,
            rootURL: files[selectedIndex].rootURL,
            modifiedAt: modifiedAt
        )
    }

    private func rebuildSearchIndex() {
        var nextIndex: [MarkdownFile.ID: String] = [:]

        for file in files {
            nextIndex[file.id] = (try? Self.readMarkdownText(from: file.url)) ?? ""
        }

        searchIndex = nextIndex
    }

    private func searchResult(for file: MarkdownFile, query: WorkspaceSearchQuery) -> WorkspaceSearchResult? {
        let canMatchFiles = searchScope != .contents
        let canMatchContents = searchScope != .files

        if canMatchFiles && query.matches(file.displayName) {
            return WorkspaceSearchResult(
                file: file,
                detail: file.folderPath ?? "File name",
                isContentMatch: false
            )
        }

        if canMatchFiles && query.matches(file.relativePath) {
            return WorkspaceSearchResult(
                file: file,
                detail: file.folderPath ?? "Path match",
                isContentMatch: false
            )
        }

        guard canMatchContents else {
            return nil
        }

        let content = searchIndex[file.id] ?? ""
        guard query.matches(content) else {
            return nil
        }

        let count = query.occurrenceCount(in: content)
        let matchCount = count == 1 ? "1 content match" : "\(count) content matches"
        let snippet = query.snippet(in: content)
        let detail = [matchCount, snippet].compactMap { $0 }.joined(separator: " - ")

        return WorkspaceSearchResult(
            file: file,
            detail: detail,
            isContentMatch: true
        )
    }

    private static func readMarkdownText(from url: URL) throws -> String {
        let data = try Data(contentsOf: url)
        return String(data: data, encoding: .utf8)
            ?? String(data: data, encoding: .utf16)
            ?? ""
    }

    private var selectedIndex: Int? {
        guard let selectedFileID else {
            return nil
        }

        return files.firstIndex { $0.id == selectedFileID }
    }
}

private struct WorkspaceSearchQuery {
    private struct Term {
        let raw: String
        let normalized: String
    }

    private let terms: [Term]

    init(_ rawValue: String) {
        var seenTerms = Set<String>()
        terms = rawValue
            .split(whereSeparator: { $0.isWhitespace })
            .compactMap { piece -> Term? in
                let raw = String(piece)
                let normalized = Self.normalized(raw)

                guard !normalized.isEmpty,
                      seenTerms.insert(normalized).inserted else {
                    return nil
                }

                return Term(raw: raw, normalized: normalized)
            }
    }

    var isEmpty: Bool {
        terms.isEmpty
    }

    func matches(_ text: String) -> Bool {
        guard !terms.isEmpty else {
            return true
        }

        let haystack = Self.normalized(text)
        return terms.allSatisfy {
            haystack.contains($0.normalized)
        }
    }

    func occurrenceCount(in text: String) -> Int {
        let haystack = Self.normalized(text)
        return terms.reduce(0) { count, term in
            count + Self.countOccurrences(of: term.normalized, in: haystack)
        }
    }

    func snippet(in text: String) -> String? {
        guard let range = firstRange(in: text) else {
            return nil
        }

        let lineStart = text[..<range.lowerBound].lastIndex(of: "\n")
            .map { text.index(after: $0) } ?? text.startIndex
        let lineEnd = text[range.upperBound...].firstIndex(of: "\n") ?? text.endIndex
        let line = Self.collapsedWhitespace(String(text[lineStart..<lineEnd]))

        guard !line.isEmpty else {
            return nil
        }

        if line.count <= 110 {
            return line
        }

        return String(line.prefix(107)) + "..."
    }

    private func firstRange(in text: String) -> Range<String.Index>? {
        for term in terms {
            if let range = text.range(
                of: term.raw,
                options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive]
            ) {
                return range
            }
        }

        return nil
    }

    private static func normalized(_ value: String) -> String {
        value.folding(
            options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive],
            locale: .current
        )
    }

    private static func countOccurrences(of needle: String, in haystack: String) -> Int {
        guard !needle.isEmpty else {
            return 0
        }

        var count = 0
        var searchRange = haystack.startIndex..<haystack.endIndex

        while let range = haystack.range(of: needle, options: [], range: searchRange) {
            count += 1
            searchRange = range.upperBound..<haystack.endIndex
        }

        return count
    }

    private static func collapsedWhitespace(_ value: String) -> String {
        value
            .components(separatedBy: .whitespacesAndNewlines)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }
}

private extension URL {
    func deletingFragment() -> URL {
        guard var components = URLComponents(url: self, resolvingAgainstBaseURL: true) else {
            return self
        }

        components.fragment = nil
        return components.url ?? self
    }
}
