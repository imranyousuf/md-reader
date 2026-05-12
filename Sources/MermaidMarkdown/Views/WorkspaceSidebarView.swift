import SwiftUI

struct WorkspaceSidebarView: View {
    @ObservedObject var workspace: WorkspaceStore

    private var selection: Binding<MarkdownFile.ID?> {
        Binding {
            workspace.selectedFileID
        } set: { newValue in
            workspace.selectFile(id: newValue)
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            SearchScopeBar(
                scope: $workspace.searchScope,
                resultCount: workspace.visibleSearchResults.count,
                hasQuery: !workspace.searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            )

            List(selection: selection) {
                Section(workspace.rootDisplayName) {
                    if workspace.visibleSearchResults.isEmpty && !workspace.searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        Text("No matching Markdown files")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .padding(.vertical, 8)
                    }

                    ForEach(workspace.visibleSearchResults) { result in
                        SidebarFileRow(
                            result: result,
                            isDirty: workspace.isDirty && workspace.selectedFileID == result.file.id
                        )
                        .tag(result.file.id)
                    }
                }
            }
            .listStyle(.sidebar)
            .scrollContentBackground(.hidden)
        }
        .searchable(text: $workspace.searchText, placement: .sidebar, prompt: "Search files and contents")
    }
}

private struct SearchScopeBar: View {
    @Binding var scope: WorkspaceSearchScope
    let resultCount: Int
    let hasQuery: Bool

    var body: some View {
        VStack(spacing: 5) {
            Picker("Search Scope", selection: $scope) {
                ForEach(WorkspaceSearchScope.allCases) { scope in
                    Label(scope.title, systemImage: scope.systemImage)
                        .tag(scope)
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .controlSize(.small)

            if hasQuery {
                Text(resultSummary)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
                    .lineLimit(1)
            }
        }
        .padding(.horizontal, 12)
        .padding(.top, 8)
        .padding(.bottom, hasQuery ? 6 : 8)
        .background(Color(nsColor: .controlBackgroundColor).opacity(0.28))
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(Color(nsColor: .separatorColor).opacity(0.35))
                .frame(height: 1)
        }
    }

    private var resultSummary: String {
        let noun = resultCount == 1 ? "result" : "results"
        return "\(resultCount) \(noun) in \(scope.title.lowercased())"
    }
}

private struct SidebarFileRow: View {
    let result: WorkspaceSearchResult
    let isDirty: Bool

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: iconName)
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(iconColor)
                .frame(width: 16)

            VStack(alignment: .leading, spacing: 2) {
                Text(result.file.displayName)
                    .lineLimit(1)

                if let detail = result.detail {
                    Text(detail)
                        .font(.caption)
                        .foregroundStyle(result.isContentMatch ? Color.primary.opacity(0.72) : Color.secondary)
                        .lineLimit(1)
                }
            }
        }
        .padding(.vertical, 3)
    }

    private var iconName: String {
        if isDirty {
            return "circle.fill"
        }

        return result.isContentMatch ? "text.magnifyingglass" : "doc.text"
    }

    private var iconColor: Color {
        if isDirty {
            return .primary
        }

        return result.isContentMatch ? .blue : .secondary
    }
}
