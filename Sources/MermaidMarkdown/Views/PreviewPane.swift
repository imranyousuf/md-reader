import SwiftUI

struct PreviewPane: View {
    let markdown: String
    let baseURL: URL?
    let zoomScale: Double
    let searchQuery: String
    let readerFontSize: Double
    let readerTheme: ReaderThemeMode
    let onOpenMarkdownLink: (URL) -> Void

    var body: some View {
        MarkdownPreviewWebView(
            html: PreviewHTMLBuilder.html(
                for: markdown,
                searchQuery: searchQuery,
                readerFontSize: readerFontSize,
                readerThemeMode: readerTheme
            ),
            baseURL: baseURL,
            zoomScale: CGFloat(zoomScale),
            onOpenMarkdownLink: onOpenMarkdownLink
        )
        .background(Color(nsColor: .textBackgroundColor))
    }

    private var previewDetail: String {
        let count = MarkdownPreprocessor.mermaidFenceCount(in: markdown)

        if count == 1 {
            return "1 Mermaid diagram"
        }

        return "\(count) Mermaid diagrams"
    }
}
