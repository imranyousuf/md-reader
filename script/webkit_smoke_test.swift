import AppKit
import Foundation
import WebKit

@MainActor
final class WebKitSmokeTest: NSObject, NSApplicationDelegate, WKNavigationDelegate {
    private var webView: WKWebView?
    private var window: NSWindow?
    private var pollCount = 0

    func applicationDidFinishLaunching(_ notification: Notification) {
        let configuration = WKWebViewConfiguration()
        configuration.defaultWebpagePreferences.allowsContentJavaScript = true

        let webView = WKWebView(frame: CGRect(x: 0, y: 0, width: 900, height: 700), configuration: configuration)
        webView.navigationDelegate = self
        webView.allowsMagnification = true
        webView.pageZoom = 1.5
        self.webView = webView

        let window = NSWindow(
            contentRect: CGRect(x: 100, y: 100, width: 900, height: 700),
            styleMask: [.titled, .closable],
            backing: .buffered,
            defer: false
        )
        window.contentView = webView
        window.orderFrontRegardless()
        self.window = window

        let html = PreviewHTMLBuilder.html(
            for: Self.smokeMarkdown,
            searchQuery: "purch flow",
            readerFontSize: 22,
            readerThemeMode: .dark
        )
        webView.loadHTMLString(html, baseURL: URL(fileURLWithPath: FileManager.default.currentDirectoryPath))

        Timer.scheduledTimer(withTimeInterval: 8, repeats: false) { _ in
            fputs("Timed out waiting for WebKit preview smoke test\n", stderr)
            exit(1)
        }
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        poll()
    }

    private func poll() {
        guard let webView else {
            exit(1)
        }

        webView.evaluateJavaScript(Self.smokeAssertionScript) { result, error in
            if let error {
                fputs("JavaScript evaluation failed: \(error.localizedDescription)\n", stderr)
                exit(1)
            }

            let status = result as? String ?? ""
            if status.hasPrefix("ok:") {
                guard abs(webView.pageZoom - 1.5) < 0.001 else {
                    fputs("WebKit preview zoom did not apply\n", stderr)
                    exit(1)
                }

                print("WebKit preview smoke test passed: Mermaid rendered, modal zoom worked, and page zoom stayed applied")
                exit(0)
            }

            if status.hasPrefix("error:") {
                fputs("\(status)\n", stderr)
                exit(1)
            }

            self.pollCount += 1
            if self.pollCount > 40 {
                fputs("Preview never reported a smoke-test result\n", stderr)
                exit(1)
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                self.poll()
            }
        }
    }

    private static let smokeMarkdown = """
        # WebKit Smoke

        The unauthenticated purchase flow repeats purchase checks through the whole document.

        ```mermaid
        flowchart TD
            A[Markdown] --> B[Mermaid SVG]
            B --> C[Popup Zoom]
        ```
        """

    private static let smokeAssertionScript = #"""
    (() => {
      const renderError = document.querySelector(".mermaid-error");
      if (renderError && renderError.textContent.includes("Preview could not render")) {
        return `error:${renderError.textContent}`;
      }

      const wrapper = document.querySelector(".mermaid-diagram");
      if (!wrapper || !wrapper.querySelector("svg")) {
        return "";
      }

      if (wrapper.getAttribute("role") !== "button") {
        return "error:diagram trigger is not keyboard accessible";
      }

      const marks = Array.from(document.querySelectorAll("mark.search-hit"))
        .map((mark) => mark.textContent.toLocaleLowerCase());
      if (marks.filter((value) => value === "purch").length < 2 || !marks.includes("flow")) {
        return `error:partial multi-term search did not highlight all expected hits: ${marks.join(",")}`;
      }

      wrapper.click();

      const modal = document.querySelector(".diagram-modal");
      if (!modal || modal.hidden) {
        return "error:diagram modal did not open";
      }

      const zoomValue = modal.querySelector(".diagram-zoom-value");
      const zoomIn = modal.querySelector("button[aria-label='Zoom in']");
      const close = modal.querySelector("button[aria-label='Close']");
      if (!zoomValue || !zoomIn || !close) {
        return "error:diagram modal controls are missing";
      }

      const before = zoomValue.textContent;
      zoomIn.click();
      const after = zoomValue.textContent;
      close.click();

      if (!modal.hidden) {
        return "error:diagram modal did not close";
      }

      if (before === after) {
        return `error:diagram zoom did not change (${before})`;
      }

      return `ok:${before}->${after}`;
    })()
    """#
}

@main
enum SmokeMain {
    @MainActor
    static func main() {
        let app = NSApplication.shared
        let delegate = WebKitSmokeTest()
        app.delegate = delegate
        app.run()
    }
}
