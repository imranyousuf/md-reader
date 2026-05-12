import SwiftUI

struct EditorPane: View {
    let title: String
    @Binding var text: String

    var body: some View {
        VStack(spacing: 0) {
            PaneHeader(title: title, systemImage: "square.and.pencil")

            TextEditor(text: $text)
                .font(.system(.body, design: .monospaced))
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
                .scrollContentBackground(.hidden)
                .background(Color(nsColor: .textBackgroundColor).opacity(0.68))
        }
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .glassSurface(cornerRadius: 18)
    }
}
