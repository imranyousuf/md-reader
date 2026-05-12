import SwiftUI

struct WorkspaceEmptyView: View {
    let title: String
    let systemImage: String
    let primaryActionTitle: String
    let primaryActionSystemImage: String
    let primaryAction: () -> Void

    var body: some View {
        VStack(spacing: 18) {
            Image(systemName: systemImage)
                .font(.system(size: 44, weight: .regular))
                .foregroundStyle(.secondary)

            Text(title)
                .font(.title3)
                .fontWeight(.semibold)

            Button(action: primaryAction) {
                Label(primaryActionTitle, systemImage: primaryActionSystemImage)
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(36)
        .glassSurface(cornerRadius: 22)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
