import AppKit
import SwiftUI
import WebKit

struct MarkdownPreviewWebView: NSViewRepresentable {
    let html: String
    let baseURL: URL?
    let zoomScale: CGFloat
    let onOpenMarkdownLink: (URL) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(onOpenMarkdownLink: onOpenMarkdownLink)
    }

    func makeNSView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.defaultWebpagePreferences.allowsContentJavaScript = true

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = context.coordinator
        webView.allowsBackForwardNavigationGestures = false
        webView.allowsMagnification = true
        return webView
    }

    func updateNSView(_ webView: WKWebView, context: Context) {
        context.coordinator.onOpenMarkdownLink = onOpenMarkdownLink
        webView.pageZoom = zoomScale

        guard context.coordinator.lastHTML != html else {
            return
        }

        context.coordinator.lastHTML = html
        webView.loadHTMLString(html, baseURL: baseURL ?? Self.previewResourceBaseURL)
    }

    private static var previewResourceBaseURL: URL {
        Bundle.module.url(forResource: "marked.umd", withExtension: "js")?
            .deletingLastPathComponent() ?? Bundle.module.bundleURL
    }

    @MainActor
    final class Coordinator: NSObject, WKNavigationDelegate {
        var lastHTML = ""
        var onOpenMarkdownLink: (URL) -> Void

        init(onOpenMarkdownLink: @escaping (URL) -> Void) {
            self.onOpenMarkdownLink = onOpenMarkdownLink
        }

        func webView(
            _ webView: WKWebView,
            decidePolicyFor navigationAction: WKNavigationAction,
            decisionHandler: @escaping @MainActor @Sendable (WKNavigationActionPolicy) -> Void
        ) {
            if navigationAction.navigationType == .linkActivated,
               let url = navigationAction.request.url {
                if url.isLocalMarkdownFile {
                    onOpenMarkdownLink(url)
                    decisionHandler(.cancel)
                    return
                }

                NSWorkspace.shared.open(url)
                decisionHandler(.cancel)
                return
            }

            decisionHandler(.allow)
        }
    }
}

private extension URL {
    var isLocalMarkdownFile: Bool {
        isFileURL && pathExtension.lowercased() == "md"
    }
}
