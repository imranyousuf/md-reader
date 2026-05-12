import Foundation

enum MarkdownPreprocessor {
    private static let mermaidFenceExpression = #"(?im)^```+\s*mermaid\b"#

    private static let bareMermaidStarters = [
        "architecture-beta",
        "block-beta",
        "c4context",
        "c4container",
        "c4component",
        "c4dynamic",
        "classdiagram",
        "erdiagram",
        "flowchart",
        "gantt",
        "gitgraph",
        "graph",
        "journey",
        "kanban",
        "mindmap",
        "packet-beta",
        "pie",
        "quadrantchart",
        "requirementdiagram",
        "sankey-beta",
        "sequencediagram",
        "statediagram",
        "timeline",
        "xychart-beta"
    ]

    static func preparedMarkdown(from text: String) -> String {
        guard mermaidFenceCount(in: text) == 0, looksLikeBareMermaid(text) else {
            return text
        }

        return """
        ```mermaid
        \(text)
        ```
        """
    }

    static func mermaidFenceCount(in text: String) -> Int {
        do {
            let expression = try NSRegularExpression(pattern: mermaidFenceExpression)
            let range = NSRange(text.startIndex..<text.endIndex, in: text)
            return expression.numberOfMatches(in: text, range: range)
        } catch {
            return 0
        }
    }

    static func looksLikeBareMermaid(_ text: String) -> Bool {
        guard mermaidFenceCount(in: text) == 0 else {
            return false
        }

        guard let firstLine = text
            .components(separatedBy: .newlines)
            .map({ $0.trimmingCharacters(in: .whitespacesAndNewlines) })
            .first(where: { !$0.isEmpty && !$0.hasPrefix("%%") }) else {
            return false
        }

        let normalized = firstLine
            .replacingOccurrences(of: #"^\s*---\s*$"#, with: "", options: .regularExpression)
            .lowercased()

        return bareMermaidStarters.contains { normalized.hasPrefix($0) }
    }
}
