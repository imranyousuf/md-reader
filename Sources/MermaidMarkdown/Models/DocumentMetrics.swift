import Foundation

struct DocumentMetrics: Equatable {
    let lineCount: Int
    let wordCount: Int
    let diagramCount: Int
    let isBareMermaid: Bool

    init(markdown: String) {
        lineCount = markdown.isEmpty ? 0 : markdown.components(separatedBy: .newlines).count
        wordCount = markdown
            .split(whereSeparator: { $0.isWhitespace || $0.isNewline })
            .count
        diagramCount = MarkdownPreprocessor.mermaidFenceCount(in: markdown)
        isBareMermaid = MarkdownPreprocessor.looksLikeBareMermaid(markdown)
    }

    var visualizedDiagramCount: Int {
        if diagramCount > 0 {
            return diagramCount
        }

        return isBareMermaid ? 1 : 0
    }
}
