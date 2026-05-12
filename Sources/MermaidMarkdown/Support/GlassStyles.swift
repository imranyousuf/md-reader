import SwiftUI

extension View {
    @ViewBuilder
    func glassSurface(cornerRadius: CGFloat = 18) -> some View {
        self
            .background(Color(nsColor: .textBackgroundColor), in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(Color(nsColor: .separatorColor).opacity(0.38), lineWidth: 1)
            }
    }
}

struct WorkspaceBackground: View {
    var body: some View {
        Color(nsColor: .textBackgroundColor)
            .ignoresSafeArea()
    }
}
