import SwiftUI

struct StatusBarView: View {
    let metrics: DocumentMetrics
    let previewMode: PreviewMode
    let fileCount: Int
    let fileTitle: String
    let statusText: String
    let isDirty: Bool
    let previewZoom: Double
    let readerFontSize: Double
    let readerTheme: ReaderThemeMode
    let canGoBack: Bool
    let canGoForward: Bool
    let onToggleSearch: () -> Void
    let onDecreaseFontSize: () -> Void
    let onIncreaseFontSize: () -> Void
    let onResetFontSize: () -> Void
    let onCycleTheme: () -> Void
    let onGoBack: () -> Void
    let onGoForward: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            HStack(spacing: 8) {
                Button(action: onDecreaseFontSize) {
                    Text("A-")
                        .frame(width: 28)
                }
                .help("Decrease Reader Font")

                Button(action: onResetFontSize) {
                    Text("Aa")
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .frame(width: 30)
                }
                .help("Reset Reader Font")

                Button(action: onIncreaseFontSize) {
                    Text("A+")
                        .frame(width: 28)
                }
                .help("Increase Reader Font")
            }
            .buttonStyle(.plain)

            Spacer()

            HStack(spacing: 14) {
                Button(action: onGoBack) {
                    Label("Previous File", systemImage: "chevron.left")
                        .labelStyle(.iconOnly)
                        .frame(width: 28)
                }
                .disabled(!canGoBack)
                .buttonStyle(.plain)
                .help("Previous Markdown File")

                VStack(spacing: 1) {
                    Text(fileTitle)
                        .font(.caption)
                        .fontWeight(.semibold)
                        .lineLimit(1)

                    Text(isDirty ? "Edited" : readerDetail)
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                        .lineLimit(1)
                }
                .frame(minWidth: 220)

                Button(action: onGoForward) {
                    Label("Next File", systemImage: "chevron.right")
                        .labelStyle(.iconOnly)
                        .frame(width: 28)
                }
                .disabled(!canGoForward)
                .buttonStyle(.plain)
                .help("Next Markdown File")
            }

            Spacer()

            Button(action: onToggleSearch) {
                Label("Search", systemImage: "magnifyingglass")
                    .labelStyle(.iconOnly)
                    .frame(width: 30)
            }
            .buttonStyle(.plain)
            .help("Search Document")

            Button(action: onCycleTheme) {
                Label(readerTheme.title, systemImage: readerTheme.systemImage)
                    .labelStyle(.iconOnly)
                    .frame(width: 30)
            }
            .buttonStyle(.plain)
            .help("Appearance: \(readerTheme.title)")

            Divider()
                .frame(height: 18)

            Text("\(Int(previewZoom * 100))%")
                .monospacedDigit()
                .fontWeight(.semibold)
                .frame(width: 44, alignment: .trailing)

            Text("\(Int(readerFontSize)) pt")
                .monospacedDigit()
                .foregroundStyle(.tertiary)
                .frame(width: 44, alignment: .trailing)
        }
        .font(.caption)
        .foregroundStyle(.secondary)
        .padding(.horizontal, 14)
        .frame(height: 44)
        .background(Color(nsColor: .textBackgroundColor))
        .overlay(alignment: .top) {
            Rectangle()
                .fill(Color(nsColor: .separatorColor).opacity(0.55))
                .frame(height: 1)
        }
    }

    private var readerDetail: String {
        if previewMode == .preview {
            return "\(metrics.wordCount) words · \(metrics.visualizedDiagramCount) diagrams"
        }

        if !statusText.isEmpty {
            return statusText
        }

        return "\(fileCount) files"
    }
}
