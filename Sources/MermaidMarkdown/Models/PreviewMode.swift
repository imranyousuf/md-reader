import Foundation

enum PreviewMode: String, CaseIterable, Identifiable {
    case editor
    case split
    case preview

    var id: String { rawValue }

    var title: String {
        switch self {
        case .editor:
            "Editor"
        case .split:
            "Split"
        case .preview:
            "Preview"
        }
    }

    var systemImage: String {
        switch self {
        case .editor:
            "square.and.pencil"
        case .split:
            "rectangle.split.2x1"
        case .preview:
            "eye"
        }
    }
}
