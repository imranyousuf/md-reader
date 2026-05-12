import Foundation
import SwiftUI
import UniformTypeIdentifiers

extension UTType {
    static let markdownSource = UTType(filenameExtension: "md", conformingTo: .plainText) ?? .plainText
    static let markdownLongSource = UTType(filenameExtension: "markdown", conformingTo: .plainText) ?? .plainText
    static let mermaidSource = UTType(filenameExtension: "mmd", conformingTo: .plainText) ?? .plainText
}

struct MarkdownDocument: FileDocument {
    static var readableContentTypes: [UTType] {
        [.markdownSource, .markdownLongSource, .mermaidSource, .plainText]
    }

    static var writableContentTypes: [UTType] {
        [.markdownSource, .markdownLongSource, .mermaidSource, .plainText]
    }

    var text: String

    init(text: String = SampleMarkdown.content) {
        self.text = text
    }

    init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents else {
            throw CocoaError(.fileReadCorruptFile)
        }

        if let utf8 = String(data: data, encoding: .utf8) {
            text = utf8
        } else if let utf16 = String(data: data, encoding: .utf16) {
            text = utf16
        } else {
            throw CocoaError(.fileReadInapplicableStringEncoding)
        }
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: Data(text.utf8))
    }
}
