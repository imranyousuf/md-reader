import Foundation

enum PreviewHTMLBuilder {
    private static let scripts = PreviewScripts.load()

    static func html(
        for markdown: String,
        searchQuery: String = "",
        readerFontSize: Double = 19,
        readerThemeMode: ReaderThemeMode = .system
    ) -> String {
        let themeClass = readerThemeMode.htmlClass
        let colorSchemeMetadata = readerThemeMode.colorSchemeMetadata
        let encodedMarkdown = String(
            decoding: (try? JSONEncoder().encode(markdown)) ?? Data(#""""#.utf8),
            as: UTF8.self
        )
        let encodedSearchQuery = String(
            decoding: (try? JSONEncoder().encode(searchQuery)) ?? Data(#""""#.utf8),
            as: UTF8.self
        )
        let encodedAssetErrors = String(
            decoding: (try? JSONEncoder().encode(scripts.errors)) ?? Data("[]".utf8),
            as: UTF8.self
        )

        return #"""
        <!doctype html>
        <html class="\#(themeClass)">
        <head>
          <meta charset="utf-8">
          <meta name="viewport" content="width=device-width, initial-scale=1">
          <meta name="color-scheme" content="\#(colorSchemeMetadata)">
          <style>
            html.theme-system,
            html.theme-light {
              --page: #ffffff;
              --text: #1f2328;
              --muted: #636c76;
              --border: rgba(60, 60, 67, 0.22);
              --code: #f1f3f5;
              --surface: #ffffff;
              --link: #0969da;
              --error-bg: #fff3f3;
              --error-border: #ffb3b3;
              --error-text: #8a1f1f;
              --mark: #fff3a3;
              --mark-current: #ffd45a;
              --overlay: rgba(248, 249, 250, 0.78);
              --modal: rgba(255, 255, 255, 0.96);
              --modal-border: rgba(60, 60, 67, 0.24);
              --control: rgba(60, 60, 67, 0.08);
              --control-hover: rgba(60, 60, 67, 0.14);
              --shadow: rgba(0, 0, 0, 0.22);
            }

            html.theme-system {
              color-scheme: light dark;
            }

            html.theme-light {
              color-scheme: light;
            }

            @media (prefers-color-scheme: dark) {
              html.theme-system {
                color-scheme: dark;
              }
            }

            @media (prefers-color-scheme: dark) {
              html.theme-system {
                --page: #000000;
                --text: #f5f5f7;
                --muted: #b8b8bf;
                --border: rgba(245, 245, 247, 0.18);
                --code: #1f1f22;
                --surface: #111113;
                --link: #8cc7ff;
                --error-bg: #321f22;
                --error-border: #7f393f;
                --error-text: #ffb8bf;
                --mark: #5f5016;
                --mark-current: #946d18;
                --overlay: rgba(0, 0, 0, 0.82);
                --modal: rgba(17, 17, 19, 0.96);
                --modal-border: rgba(245, 245, 247, 0.18);
                --control: rgba(245, 245, 247, 0.12);
                --control-hover: rgba(245, 245, 247, 0.18);
                --shadow: rgba(0, 0, 0, 0.62);
              }
            }

            html.theme-dark {
              color-scheme: dark;
              --page: #000000;
              --text: #f5f5f7;
              --muted: #b8b8bf;
              --border: rgba(245, 245, 247, 0.18);
              --code: #1f1f22;
              --surface: #111113;
              --link: #8cc7ff;
              --error-bg: #321f22;
              --error-border: #7f393f;
              --error-text: #ffb8bf;
              --mark: #5f5016;
              --mark-current: #946d18;
              --overlay: rgba(0, 0, 0, 0.82);
              --modal: rgba(17, 17, 19, 0.96);
              --modal-border: rgba(245, 245, 247, 0.18);
              --control: rgba(245, 245, 247, 0.12);
              --control-hover: rgba(245, 245, 247, 0.18);
              --shadow: rgba(0, 0, 0, 0.62);
            }

            * {
              box-sizing: border-box;
            }

            html,
            body {
              margin: 0;
              min-height: 100%;
              background: var(--page);
              color: var(--text);
              font-family: "SF Pro Rounded", "SF Pro Display", -apple-system, BlinkMacSystemFont, "Helvetica Neue", sans-serif;
              font-size: \#(readerFontSize)px;
              font-weight: 420;
              line-height: 1.56;
            }

            body {
              padding: 36px 48px 92px;
            }

            body.diagram-modal-open {
              overflow: hidden;
            }

            #content {
              max-width: 850px;
              margin: 0 auto;
            }

            h1,
            h2,
            h3,
            h4 {
              line-height: 1.22;
              margin: 1.5em 0 0.55em;
              font-family: "SF Pro Rounded", "SF Pro Display", -apple-system, BlinkMacSystemFont, sans-serif;
              font-weight: 790;
              letter-spacing: 0;
            }

            h1:first-child,
            h2:first-child,
            h3:first-child {
              margin-top: 0;
            }

            h1 {
              font-size: 2.75rem;
            }

            h2 {
              font-size: 2rem;
              padding-bottom: 0.28rem;
              border-bottom: 1px solid var(--border);
            }

            h3 {
              font-size: 1.48rem;
            }

            p {
              letter-spacing: 0;
            }

            p,
            ul,
            ol,
            table,
            blockquote,
            pre,
            .mermaid-diagram,
            .mermaid-error {
              margin: 0 0 1rem;
            }

            a {
              color: var(--link);
            }

            blockquote {
              border-left: 3px solid var(--border);
              color: var(--muted);
              padding: 0.2rem 0 0.2rem 1rem;
            }

            code {
              background: var(--code);
              border-radius: 5px;
              font-family: "SF Mono", Menlo, monospace;
              font-size: 0.86em;
              padding: 0.12em 0.35em;
            }

            pre {
              background: var(--code);
              border: 1px solid var(--border);
              border-radius: 8px;
              overflow: auto;
              padding: 1.05rem 1.15rem;
            }

            pre code {
              background: transparent;
              border-radius: 0;
              padding: 0;
            }

            table {
              border-collapse: collapse;
              width: 100%;
            }

            th,
            td {
              border: 1px solid var(--border);
              padding: 0.45rem 0.6rem;
              text-align: left;
            }

            th {
              background: var(--code);
            }

            img,
            svg {
              max-width: 100%;
              height: auto;
            }

            .mermaid-diagram {
              background: var(--surface);
              border: 1px solid var(--border);
              border-radius: 8px;
              cursor: zoom-in;
              overflow: auto;
              padding: 1rem;
              position: relative;
              transition: border-color 0.16s ease, box-shadow 0.16s ease, transform 0.16s ease;
            }

            .mermaid-diagram:hover {
              box-shadow: 0 12px 34px var(--shadow);
              transform: translateY(-1px);
            }

            .mermaid-diagram:focus-visible {
              outline: 3px solid var(--link);
              outline-offset: 4px;
            }

            .mermaid-diagram svg {
              display: block;
              margin: 0 auto;
            }

            .mermaid-error {
              background: var(--error-bg);
              border: 1px solid var(--error-border);
              border-radius: 8px;
              color: var(--error-text);
              padding: 0.9rem 1rem;
              white-space: pre-wrap;
            }

            mark.search-hit {
              background: var(--mark);
              border-radius: 4px;
              color: inherit;
              padding: 0 0.1em;
            }

            mark.search-hit.current {
              background: var(--mark-current);
              outline: 1px solid rgba(0, 0, 0, 0.12);
            }

            .empty {
              color: var(--muted);
              display: grid;
              min-height: 240px;
              place-items: center;
              text-align: center;
            }

            .diagram-modal[hidden] {
              display: none;
            }

            .diagram-modal {
              background: var(--overlay);
              backdrop-filter: blur(18px);
              -webkit-backdrop-filter: blur(18px);
              display: flex;
              flex-direction: column;
              inset: 0;
              position: fixed;
              z-index: 9999;
            }

            .diagram-toolbar {
              align-items: center;
              background: var(--modal);
              border-bottom: 1px solid var(--modal-border);
              display: flex;
              flex: 0 0 58px;
              gap: 12px;
              justify-content: space-between;
              padding: 0 16px;
              box-shadow: 0 16px 42px var(--shadow);
            }

            .diagram-title {
              color: var(--text);
              font-size: 0.82rem;
              font-weight: 720;
              overflow: hidden;
              text-overflow: ellipsis;
              white-space: nowrap;
            }

            .diagram-actions {
              align-items: center;
              display: flex;
              gap: 8px;
            }

            .diagram-actions button {
              appearance: none;
              -webkit-appearance: none;
              background: var(--control);
              border: 1px solid var(--modal-border);
              border-radius: 7px;
              color: var(--text);
              font: 700 13px/1 "SF Pro Rounded", -apple-system, BlinkMacSystemFont, sans-serif;
              min-width: 34px;
              padding: 8px 10px;
            }

            .diagram-actions button:hover {
              background: var(--control-hover);
            }

            .diagram-actions button:active {
              transform: translateY(1px);
            }

            .diagram-zoom-value {
              color: var(--muted);
              font: 700 12px/1 "SF Mono", Menlo, monospace;
              min-width: 48px;
              text-align: center;
            }

            .diagram-stage {
              display: grid;
              flex: 1 1 auto;
              overflow: auto;
              padding: 34px;
              place-items: center;
            }

            .diagram-stage.dragging {
              cursor: grabbing;
            }

            .diagram-canvas {
              background: var(--surface);
              border: 1px solid var(--modal-border);
              border-radius: 10px;
              box-shadow: 0 28px 80px var(--shadow);
              padding: 22px;
            }

            .diagram-canvas svg {
              display: block;
              height: auto;
              max-width: none;
              width: auto;
            }
          </style>
          <script>
          \#(scripts.dompurify)
          </script>
          <script>
          \#(scripts.marked)
          </script>
          <script>
          \#(scripts.mermaid)
          </script>
        </head>
        <body>
          <main id="content"><div class="empty">Rendering preview</div></main>
          <script>
            const markdownSource = \#(encodedMarkdown);
            const searchQuery = \#(encodedSearchQuery);
            const previewAssetErrors = \#(encodedAssetErrors);
            const diagramModalState = {
              modal: null,
              stage: null,
              canvas: null,
              zoomValue: null,
              closeButton: null,
              svg: null,
              baseWidth: 0,
              baseHeight: 0,
              scale: 1,
              dragging: false,
              dragStartX: 0,
              dragStartY: 0,
              scrollStartLeft: 0,
              scrollStartTop: 0
            };

            function showRenderError(error) {
              const content = document.getElementById("content");
              content.innerHTML = "";

              const message = document.createElement("div");
              message.className = "mermaid-error";
              message.textContent = `Preview could not render:\n${error.message || error}`;
              content.appendChild(message);
            }

            function escapeHTML(value) {
              return String(value)
                .replace(/&/g, "&amp;")
                .replace(/</g, "&lt;")
                .replace(/>/g, "&gt;")
                .replace(/"/g, "&quot;")
                .replace(/'/g, "&#39;");
            }

            function codeRenderer(tokenOrCode, infostring) {
              const text = typeof tokenOrCode === "object" ? tokenOrCode.text : tokenOrCode;
              const rawLanguage = typeof tokenOrCode === "object" ? tokenOrCode.lang : infostring;
              const language = String(rawLanguage || "").trim().split(/\s+/)[0].toLowerCase();

              if (language === "mermaid") {
                return `<pre class="mermaid-source">${escapeHTML(text || "")}</pre>`;
              }

              const className = language ? ` class="language-${escapeHTML(language)}"` : "";
              return `<pre><code${className}>${escapeHTML(text || "")}</code></pre>`;
            }

            function configureMarked() {
              if (previewAssetErrors.length > 0) {
                throw new Error(previewAssetErrors.join("\n"));
              }

              if (!window.marked) {
                throw new Error("The Markdown renderer did not load.");
              }

              marked.use({
                renderer: {
                  code: codeRenderer
                }
              });
            }

            function configureMermaid() {
              if (!window.mermaid) {
                throw new Error("The Mermaid renderer did not load.");
              }

              mermaid.initialize({
                startOnLoad: false,
                securityLevel: "strict",
                theme: isDarkTheme() ? "dark" : "default"
              });
            }

            function isDarkTheme() {
              const root = document.documentElement;
              if (root.classList.contains("theme-dark")) {
                return true;
              }
              if (root.classList.contains("theme-light")) {
                return false;
              }
              return window.matchMedia &&
                window.matchMedia("(prefers-color-scheme: dark)").matches;
            }

            function makeDiagramButton(label, text, action) {
              const button = document.createElement("button");
              button.type = "button";
              button.textContent = text;
              button.title = label;
              button.setAttribute("aria-label", label);
              button.addEventListener("click", action);
              return button;
            }

            function ensureDiagramModal() {
              if (diagramModalState.modal) {
                return;
              }

              const modal = document.createElement("div");
              modal.className = "diagram-modal";
              modal.hidden = true;
              modal.setAttribute("role", "dialog");
              modal.setAttribute("aria-modal", "true");
              modal.setAttribute("aria-label", "Mermaid diagram");

              const toolbar = document.createElement("div");
              toolbar.className = "diagram-toolbar";

              const title = document.createElement("div");
              title.className = "diagram-title";
              title.textContent = "Mermaid diagram";

              const actions = document.createElement("div");
              actions.className = "diagram-actions";

              const zoomValue = document.createElement("span");
              zoomValue.className = "diagram-zoom-value";
              zoomValue.textContent = "100%";

              const closeButton = makeDiagramButton("Close", "x", closeDiagramModal);

              actions.append(
                makeDiagramButton("Zoom out", "-", () => setDiagramScale(diagramModalState.scale - 0.25)),
                makeDiagramButton("Fit", "Fit", fitDiagramZoom),
                makeDiagramButton("Zoom in", "+", () => setDiagramScale(diagramModalState.scale + 0.25)),
                zoomValue,
                closeButton
              );

              const stage = document.createElement("div");
              stage.className = "diagram-stage";

              const canvas = document.createElement("div");
              canvas.className = "diagram-canvas";
              stage.appendChild(canvas);

              toolbar.append(title, actions);
              modal.append(toolbar, stage);
              document.body.appendChild(modal);

              stage.addEventListener("wheel", (event) => {
                if (!diagramModalState.svg || (!event.metaKey && !event.ctrlKey)) {
                  return;
                }

                event.preventDefault();
                setDiagramScale(diagramModalState.scale + (event.deltaY < 0 ? 0.15 : -0.15));
              }, { passive: false });

              stage.addEventListener("dblclick", fitDiagramZoom);
              stage.addEventListener("mousedown", (event) => {
                if (!diagramModalState.svg || event.button !== 0) {
                  return;
                }

                diagramModalState.dragging = true;
                diagramModalState.dragStartX = event.clientX;
                diagramModalState.dragStartY = event.clientY;
                diagramModalState.scrollStartLeft = stage.scrollLeft;
                diagramModalState.scrollStartTop = stage.scrollTop;
                stage.classList.add("dragging");
                event.preventDefault();
              });

              window.addEventListener("mousemove", (event) => {
                if (!diagramModalState.dragging) {
                  return;
                }

                stage.scrollLeft = diagramModalState.scrollStartLeft - (event.clientX - diagramModalState.dragStartX);
                stage.scrollTop = diagramModalState.scrollStartTop - (event.clientY - diagramModalState.dragStartY);
              });

              window.addEventListener("mouseup", () => {
                diagramModalState.dragging = false;
                stage.classList.remove("dragging");
              });

              window.addEventListener("keydown", (event) => {
                if (!diagramModalState.modal || diagramModalState.modal.hidden) {
                  return;
                }

                if (event.key === "Escape") {
                  event.preventDefault();
                  closeDiagramModal();
                } else if (event.key === "+" || event.key === "=") {
                  event.preventDefault();
                  setDiagramScale(diagramModalState.scale + 0.25);
                } else if (event.key === "-") {
                  event.preventDefault();
                  setDiagramScale(diagramModalState.scale - 0.25);
                } else if (event.key === "0") {
                  event.preventDefault();
                  fitDiagramZoom();
                }
              });

              diagramModalState.modal = modal;
              diagramModalState.stage = stage;
              diagramModalState.canvas = canvas;
              diagramModalState.zoomValue = zoomValue;
              diagramModalState.closeButton = closeButton;
            }

            function wireDiagramModalTrigger(wrapper) {
              wrapper.tabIndex = 0;
              wrapper.setAttribute("role", "button");
              wrapper.setAttribute("aria-label", "Open Mermaid diagram");
              wrapper.title = "Open Mermaid diagram";

              wrapper.addEventListener("click", () => {
                openDiagramModal(wrapper);
              });

              wrapper.addEventListener("keydown", (event) => {
                if (event.key === "Enter" || event.key === " ") {
                  event.preventDefault();
                  openDiagramModal(wrapper);
                }
              });
            }

            function openDiagramModal(wrapper) {
              const sourceSVG = wrapper.querySelector("svg");
              if (!sourceSVG) {
                return;
              }

              ensureDiagramModal();

              const clone = sourceSVG.cloneNode(true);
              const sourceRect = sourceSVG.getBoundingClientRect();
              const viewBox = sourceSVG.viewBox && sourceSVG.viewBox.baseVal;
              const viewBoxWidth = viewBox && viewBox.width ? viewBox.width : 0;
              const viewBoxHeight = viewBox && viewBox.height ? viewBox.height : 0;

              diagramModalState.baseWidth = Math.max(Math.ceil(sourceRect.width), Math.ceil(viewBoxWidth), 320);
              diagramModalState.baseHeight = Math.max(Math.ceil(sourceRect.height), Math.ceil(viewBoxHeight), 220);
              diagramModalState.scale = 1;
              diagramModalState.svg = clone;
              diagramModalState.canvas.replaceChildren(clone);

              diagramModalState.modal.hidden = false;
              document.body.classList.add("diagram-modal-open");
              fitDiagramZoom();
              diagramModalState.closeButton.focus();
            }

            function closeDiagramModal() {
              if (!diagramModalState.modal) {
                return;
              }

              diagramModalState.modal.hidden = true;
              diagramModalState.canvas.replaceChildren();
              diagramModalState.svg = null;
              diagramModalState.dragging = false;
              document.body.classList.remove("diagram-modal-open");
            }

            function fitDiagramZoom() {
              if (!diagramModalState.svg || !diagramModalState.stage) {
                return;
              }

              const availableWidth = Math.max(diagramModalState.stage.clientWidth - 96, 320);
              const availableHeight = Math.max(diagramModalState.stage.clientHeight - 96, 240);
              const fitScale = Math.min(
                1,
                availableWidth / diagramModalState.baseWidth,
                availableHeight / diagramModalState.baseHeight
              );
              setDiagramScale(fitScale);
            }

            function setDiagramScale(nextScale) {
              if (!diagramModalState.svg) {
                return;
              }

              const stage = diagramModalState.stage;
              const centerX = stage.scrollWidth
                ? (stage.scrollLeft + stage.clientWidth / 2) / stage.scrollWidth
                : 0.5;
              const centerY = stage.scrollHeight
                ? (stage.scrollTop + stage.clientHeight / 2) / stage.scrollHeight
                : 0.5;

              diagramModalState.scale = Math.min(6, Math.max(0.15, nextScale));
              updateDiagramZoom();

              requestAnimationFrame(() => {
                stage.scrollLeft = stage.scrollWidth * centerX - stage.clientWidth / 2;
                stage.scrollTop = stage.scrollHeight * centerY - stage.clientHeight / 2;
              });
            }

            function updateDiagramZoom() {
              const width = Math.round(diagramModalState.baseWidth * diagramModalState.scale);
              const height = Math.round(diagramModalState.baseHeight * diagramModalState.scale);
              diagramModalState.svg.style.width = `${width}px`;
              diagramModalState.svg.style.height = `${height}px`;
              diagramModalState.svg.style.maxWidth = "none";
              diagramModalState.zoomValue.textContent = `${Math.round(diagramModalState.scale * 100)}%`;
            }

            async function renderMermaidBlocks() {
              const blocks = Array.from(document.querySelectorAll("pre.mermaid-source"));

              for (const [index, block] of blocks.entries()) {
                const diagramSource = block.textContent || "";
                const wrapper = document.createElement("div");
                wrapper.className = "mermaid-diagram";

                try {
                  const id = `mermaid-${Date.now()}-${index}`;
                  const result = await mermaid.render(id, diagramSource);
                  wrapper.innerHTML = result.svg;
                  wireDiagramModalTrigger(wrapper);
                } catch (error) {
                  wrapper.className = "mermaid-error";
                  wrapper.textContent = `Mermaid could not render this diagram:\n${error.message || error}`;
                }

                block.replaceWith(wrapper);
              }
            }

            async function renderDocument() {
              const content = document.getElementById("content");

              if (!markdownSource.trim()) {
                content.innerHTML = "<div class='empty'>Empty document</div>";
                return;
              }

              configureMarked();
              configureMermaid();

              const dirtyHTML = marked.parse(markdownSource, { gfm: true, breaks: false });
              if (!window.DOMPurify) {
                throw new Error("The HTML sanitizer did not load.");
              }

              content.innerHTML = DOMPurify.sanitize(dirtyHTML, {
                ADD_ATTR: ["target", "rel", "class"]
              });

              for (const link of content.querySelectorAll("a[href]")) {
                link.setAttribute("target", "_blank");
                link.setAttribute("rel", "noreferrer");
              }

              await renderMermaidBlocks();
              applySearchHighlight(searchQuery);
            }

            function applySearchHighlight(query) {
              const terms = searchTerms(query);
              if (terms.length === 0) {
                return;
              }

              const content = document.getElementById("content");
              const walker = document.createTreeWalker(
                content,
                NodeFilter.SHOW_TEXT,
                {
                  acceptNode(node) {
                    if (!node.nodeValue || !node.nodeValue.trim()) {
                      return NodeFilter.FILTER_REJECT;
                    }

                    const parent = node.parentElement;
                    if (!parent || parent.closest("script, style, svg, .mermaid-diagram, .mermaid-error")) {
                      return NodeFilter.FILTER_REJECT;
                    }

                    return rangesForSearchTerms(node.nodeValue, terms).length > 0
                      ? NodeFilter.FILTER_ACCEPT
                      : NodeFilter.FILTER_REJECT;
                  }
                }
              );

              const nodes = [];
              while (walker.nextNode()) {
                nodes.push(walker.currentNode);
              }

              for (const node of nodes) {
                const text = node.nodeValue;
                const ranges = rangesForSearchTerms(text, terms);
                if (ranges.length === 0) {
                  continue;
                }

                const fragment = document.createDocumentFragment();
                let cursor = 0;

                for (const range of ranges) {
                  if (range.start > cursor) {
                    fragment.appendChild(document.createTextNode(text.slice(cursor, range.start)));
                  }

                  const mark = document.createElement("mark");
                  mark.className = "search-hit";
                  mark.textContent = text.slice(range.start, range.end);
                  fragment.appendChild(mark);

                  cursor = range.end;
                }

                if (cursor < text.length) {
                  fragment.appendChild(document.createTextNode(text.slice(cursor)));
                }

                node.replaceWith(fragment);
              }

              const firstHit = content.querySelector("mark.search-hit");
              if (firstHit) {
                firstHit.classList.add("current");
                firstHit.scrollIntoView({ block: "center", inline: "nearest" });
              }
            }

            function searchTerms(query) {
              const seen = new Set();
              return query
                .trim()
                .split(/\s+/)
                .map((term) => term.toLocaleLowerCase())
                .filter((term) => {
                  if (!term || seen.has(term)) {
                    return false;
                  }

                  seen.add(term);
                  return true;
                });
            }

            function rangesForSearchTerms(text, terms) {
              const lowerText = text.toLocaleLowerCase();
              const ranges = [];

              for (const term of terms) {
                let cursor = 0;
                let index = lowerText.indexOf(term, cursor);

                while (index !== -1) {
                  ranges.push({
                    start: index,
                    end: index + term.length
                  });
                  cursor = index + term.length;
                  index = lowerText.indexOf(term, cursor);
                }
              }

              ranges.sort((first, second) => {
                if (first.start !== second.start) {
                  return first.start - second.start;
                }

                return second.end - first.end;
              });

              const merged = [];
              for (const range of ranges) {
                const previous = merged[merged.length - 1];
                if (!previous || range.start > previous.end) {
                  merged.push({ ...range });
                } else if (range.end > previous.end) {
                  previous.end = range.end;
                }
              }

              return merged;
            }

            function bootPreview() {
              renderDocument().catch(showRenderError);
            }

            if (document.readyState === "loading") {
              window.addEventListener("DOMContentLoaded", bootPreview, { once: true });
            } else {
              bootPreview();
            }
          </script>
        </body>
        </html>
        """#
    }
}

private struct PreviewScripts {
    let dompurify: String
    let marked: String
    let mermaid: String
    let errors: [String]

    static func load() -> PreviewScripts {
        var errors: [String] = []

        return PreviewScripts(
            dompurify: loadScript(named: "purify.min", errors: &errors),
            marked: loadScript(named: "marked.umd", errors: &errors),
            mermaid: loadScript(named: "mermaid.min", errors: &errors),
            errors: errors
        )
    }

    private static func loadScript(named name: String, errors: inout [String]) -> String {
        guard let url = resourceURL(for: name, withExtension: "js") else {
            errors.append("Missing bundled renderer asset: \(name).js")
            return ""
        }

        do {
            return try String(contentsOf: url, encoding: .utf8)
                .replacingOccurrences(of: "</script", with: #"<\/script"#, options: .caseInsensitive)
        } catch {
            errors.append("Could not read bundled renderer asset \(name).js: \(error.localizedDescription)")
            return ""
        }
    }

    private static func resourceURL(for name: String, withExtension fileExtension: String) -> URL? {
        if let url = Bundle.main.url(forResource: name, withExtension: fileExtension) {
            return url
        }

        let resourceBundleName = "MermaidMarkdown_MermaidMarkdown.bundle"
        let executableDirectory = Bundle.main.executableURL?.deletingLastPathComponent()
        let contentsDirectory = executableDirectory?.deletingLastPathComponent()

        let candidateBundleURLs = [
            Bundle.main.resourceURL?.appendingPathComponent(resourceBundleName),
            Bundle.main.bundleURL.appendingPathComponent(resourceBundleName),
            executableDirectory?.appendingPathComponent(resourceBundleName),
            contentsDirectory?.appendingPathComponent("Resources").appendingPathComponent(resourceBundleName)
        ].compactMap { $0 }

        for bundleURL in candidateBundleURLs {
            guard let bundle = Bundle(url: bundleURL),
                  let url = bundle.url(forResource: name, withExtension: fileExtension) else {
                continue
            }

            return url
        }

        return nil
    }
}
