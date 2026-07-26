import SwiftUI

/// SwiftUI の View を A4 の PDF として書き出すユーティリティ。
enum PDFExporter {

    static let a4 = CGSize(width: 595, height: 842)

    @MainActor
    static func export<Content: View>(_ content: Content, fileName: String) -> URL? {
        let renderer = ImageRenderer(
            content: content
                .frame(width: a4.width, height: a4.height)
                .background(Color.white)
        )
        renderer.scale = 2

        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent(fileName)
            .appendingPathExtension("pdf")

        var mediaBox = CGRect(origin: .zero, size: a4)
        guard let context = CGContext(url as CFURL, mediaBox: &mediaBox, nil) else {
            return nil
        }

        renderer.render { _, render in
            context.beginPDFPage(nil)
            render(context)
            context.endPDFPage()
        }
        context.closePDF()
        return url
    }
}
