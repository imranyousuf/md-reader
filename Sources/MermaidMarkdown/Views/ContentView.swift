import SwiftUI

struct ContentView: View {
    @StateObject private var workspace = WorkspaceStore()
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage("previewMode") private var previewModeValue = PreviewMode.preview.rawValue
    @SceneStorage("previewZoom") private var previewZoom = 1.0
    @AppStorage("readerFontSize") private var readerFontSize = 22.0
    @AppStorage("readerThemeMode") private var readerThemeModeValue = ReaderThemeMode.system.rawValue
    @State private var previewSearchText = ""
    @State private var isPreviewSearchVisible = false
    @FocusState private var isPreviewSearchFocused: Bool
    @State private var renderedMarkdown = ""
    @State private var pendingRenderTask: Task<Void, Never>?
    @State private var didOpenLaunchFolder = false

    private var previewMode: Binding<PreviewMode> {
        Binding {
            PreviewMode(rawValue: previewModeValue) ?? .split
        } set: { newValue in
            previewModeValue = newValue.rawValue
        }
    }

    private var readerTheme: ReaderThemeMode {
        ReaderThemeMode(rawValue: readerThemeModeValue) ?? .system
    }

    private var metrics: DocumentMetrics {
        DocumentMetrics(markdown: workspace.editorText)
    }

    var body: some View {
        NavigationSplitView {
            if workspace.rootURL == nil {
                WorkspaceEmptyView(
                    title: "No Folder Open",
                    systemImage: "folder",
                    primaryActionTitle: "Open Folder",
                    primaryActionSystemImage: "folder.badge.plus",
                    primaryAction: workspace.openFolderFromPanel
                )
            } else {
                WorkspaceSidebarView(workspace: workspace)
                    .navigationSplitViewColumnWidth(min: 220, ideal: 280, max: 420)
            }
        } detail: {
            VStack(spacing: 0) {
                detailWorkspace
                    .padding(previewMode.wrappedValue == .preview ? 0 : 12)

                StatusBarView(
                    metrics: metrics,
                    previewMode: previewMode.wrappedValue,
                    fileCount: workspace.files.count,
                    fileTitle: workspace.selectedFile?.displayName ?? workspace.rootDisplayName,
                    statusText: workspace.statusText,
                    isDirty: workspace.isDirty,
                    previewZoom: previewZoom,
                    readerFontSize: readerFontSize,
                    readerTheme: readerTheme,
                    canGoBack: workspace.canSelectPreviousFile,
                    canGoForward: workspace.canSelectNextFile,
                    onToggleSearch: togglePreviewSearch,
                    onDecreaseFontSize: decreaseReaderFontSize,
                    onIncreaseFontSize: increaseReaderFontSize,
                    onResetFontSize: resetReaderFontSize,
                    onCycleTheme: cycleReaderTheme,
                    onGoBack: workspace.selectPreviousFile,
                    onGoForward: workspace.selectNextFile
                )
            }
            .background(WorkspaceBackground())
        }
        .toolbar {
            ToolbarItemGroup {
                Button {
                    workspace.openFolderFromPanel()
                } label: {
                    Label("Open Folder", systemImage: "folder")
                }
                .help("Open Folder")

                Button {
                    workspace.reloadFiles()
                } label: {
                    Label("Refresh", systemImage: "arrow.clockwise")
                }
                .disabled(workspace.rootURL == nil)
                .help("Refresh Markdown Files")

                Button {
                    workspace.saveSelectedFile()
                } label: {
                    Label("Save", systemImage: "square.and.arrow.down")
                }
                .disabled(workspace.selectedFile == nil || !workspace.isDirty)
                .help("Save File")

                Button {
                    toggleMarkdownVisibility()
                } label: {
                    Label(
                        previewMode.wrappedValue == .preview ? "Show Markdown" : "Hide Markdown",
                        systemImage: previewMode.wrappedValue == .preview ? "sidebar.left" : "book.pages"
                    )
                }
                .keyboardShortcut("e", modifiers: [.command, .shift])
                .help(previewMode.wrappedValue == .preview ? "Show Markdown Source" : "Hide Markdown Source")

                Picker("View", selection: previewMode) {
                    ForEach(PreviewMode.allCases) { mode in
                        Label(mode.title, systemImage: mode.systemImage)
                            .tag(mode)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 270)

                Menu {
                    ForEach(ReaderThemeMode.allCases) { mode in
                        Button {
                            readerThemeModeValue = mode.rawValue
                        } label: {
                            Label(mode.title, systemImage: mode.systemImage)
                        }
                    }
                } label: {
                    Label(readerTheme.title, systemImage: readerTheme.systemImage)
                }
                .help("Reader Appearance")

                if isPreviewSearchVisible {
                    TextField("Search document", text: $previewSearchText)
                        .textFieldStyle(.roundedBorder)
                        .focused($isPreviewSearchFocused)
                        .frame(width: 220)
                        .onSubmit {
                            isPreviewSearchFocused = false
                        }

                    if !previewSearchText.isEmpty {
                        Button {
                            previewSearchText = ""
                        } label: {
                            Label("Clear Search", systemImage: "xmark.circle.fill")
                        }
                        .help("Clear Search")
                    }
                }

                Button {
                    togglePreviewSearch()
                } label: {
                    Label("Search", systemImage: "magnifyingglass")
                }
                .keyboardShortcut("f", modifiers: [.command])
                .help("Search Document")

                Button {
                    zoomPreviewOut()
                } label: {
                    Label("Zoom Out", systemImage: "minus.magnifyingglass")
                }
                .disabled(previewZoom <= Self.minimumPreviewZoom)
                .keyboardShortcut("-", modifiers: [.command])
                .help("Zoom Out")

                Button {
                    resetPreviewZoom()
                } label: {
                    Text("\(Int(previewZoom * 100))%")
                        .monospacedDigit()
                        .frame(minWidth: 44)
                }
                .keyboardShortcut("0", modifiers: [.command])
                .help("Reset Preview Zoom")

                Button {
                    zoomPreviewIn()
                } label: {
                    Label("Zoom In", systemImage: "plus.magnifyingglass")
                }
                .disabled(previewZoom >= Self.maximumPreviewZoom)
                .keyboardShortcut("=", modifiers: [.command])
                .help("Zoom In")
            }
        }
        .onAppear {
            renderedMarkdown = workspace.editorText
            openLaunchFolderIfNeeded()
        }
        .onChange(of: workspace.editorText) { _, newValue in
            schedulePreviewUpdate(for: newValue)
        }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active {
                workspace.saveSelectedFile()
            }
        }
        .preferredColorScheme(readerTheme.colorScheme)
    }

    @ViewBuilder
    private var detailWorkspace: some View {
        if workspace.rootURL != nil && workspace.files.isEmpty {
            WorkspaceEmptyView(
                title: "No .md Files",
                systemImage: "doc.text.magnifyingglass",
                primaryActionTitle: "Refresh",
                primaryActionSystemImage: "arrow.clockwise",
                primaryAction: {
                    workspace.reloadFiles()
                }
            )
        } else if workspace.selectedFile == nil {
            WorkspaceEmptyView(
                title: "Select a File",
                systemImage: "doc.text",
                primaryActionTitle: "Open Folder",
                primaryActionSystemImage: "folder",
                primaryAction: workspace.openFolderFromPanel
            )
        } else {
            activeWorkspace
        }
    }

    @ViewBuilder
    private var activeWorkspace: some View {
        if #available(macOS 26.0, *) {
            GlassEffectContainer(spacing: 14) {
                activeWorkspaceContent
            }
        } else {
            activeWorkspaceContent
        }
    }

    @ViewBuilder
    private var activeWorkspaceContent: some View {
        switch previewMode.wrappedValue {
        case .editor:
            editorPane
        case .split:
            HSplitView {
                editorPane
                    .frame(minWidth: 360)

                previewPane
                    .frame(minWidth: 360)
            }
        case .preview:
            previewPane
        }
    }

    private var editorPane: some View {
        EditorPane(
            title: workspace.selectedFile?.displayName ?? "Editor",
            text: Binding {
                workspace.editorText
            } set: { newValue in
                workspace.updateEditorText(newValue)
            }
        )
    }

    private var previewPane: some View {
        PreviewPane(
            markdown: MarkdownPreprocessor.preparedMarkdown(from: renderedMarkdown),
            baseURL: workspace.selectedFile?.url.deletingLastPathComponent(),
            zoomScale: previewZoom,
            searchQuery: previewSearchText,
            readerFontSize: readerFontSize,
            readerTheme: readerTheme,
            onOpenMarkdownLink: { url in
                workspace.selectFile(url: url)
            }
        )
    }

    private func schedulePreviewUpdate(for newValue: String) {
        pendingRenderTask?.cancel()
        pendingRenderTask = Task {
            try? await Task.sleep(nanoseconds: 180_000_000)

            guard !Task.isCancelled else {
                return
            }

            await MainActor.run {
                renderedMarkdown = newValue
            }
        }
    }

    private func openLaunchFolderIfNeeded() {
        guard !didOpenLaunchFolder else {
            return
        }

        didOpenLaunchFolder = true

        guard let path = CommandLine.arguments.dropFirst().first(where: { !$0.hasPrefix("-") }) else {
            return
        }

        let url = URL(fileURLWithPath: path).standardizedFileURL
        var isDirectory: ObjCBool = false

        guard FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory),
              isDirectory.boolValue else {
            return
        }

        workspace.openFolder(url)
    }

    private static let minimumPreviewZoom = 0.5
    private static let maximumPreviewZoom = 3.0
    private static let previewZoomStep = 0.15
    private static let minimumReaderFontSize = 15.0
    private static let maximumReaderFontSize = 34.0

    private func zoomPreviewIn() {
        previewZoom = min(Self.maximumPreviewZoom, previewZoom + Self.previewZoomStep)
    }

    private func zoomPreviewOut() {
        previewZoom = max(Self.minimumPreviewZoom, previewZoom - Self.previewZoomStep)
    }

    private func resetPreviewZoom() {
        previewZoom = 1.0
    }

    private func decreaseReaderFontSize() {
        readerFontSize = max(Self.minimumReaderFontSize, readerFontSize - 1)
    }

    private func increaseReaderFontSize() {
        readerFontSize = min(Self.maximumReaderFontSize, readerFontSize + 1)
    }

    private func resetReaderFontSize() {
        readerFontSize = 22.0
    }

    private func cycleReaderTheme() {
        readerThemeModeValue = readerTheme.next.rawValue
    }

    private func toggleMarkdownVisibility() {
        previewModeValue = previewMode.wrappedValue == .preview
            ? PreviewMode.split.rawValue
            : PreviewMode.preview.rawValue
    }

    private func togglePreviewSearch() {
        isPreviewSearchVisible.toggle()
        if isPreviewSearchVisible {
            isPreviewSearchFocused = true
        } else {
            previewSearchText = ""
        }
    }
}
