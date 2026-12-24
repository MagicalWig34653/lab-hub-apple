import CoreGraphics
import Foundation
import ImageIO
import Testing

/// The docs app ships the flat LAB docs symbol: every icon slot has a file of the right size on the right ground.
struct AppIconTests {
    private struct Catalog: Decodable {
        struct Image: Decodable {
            struct Appearance: Decodable { let value: String }
            let filename: String?
            let size: String
            let scale: String?
            let platform: String?
            let idiom: String
            let appearances: [Appearance]?
        }
        let images: [Image]
    }

    @Test func everySlotShowsTheSymbol() throws {
        var root = URL(filePath: #filePath)
        for _ in 0..<5 { root.deleteLastPathComponent() }
        // The Watch app has its own set: one catalog for all three leaves an unassigned image in the Mac build.
        let shared = try images(in: root.appending(path: "Sources/Docs/Assets.xcassets/AppIcon.appiconset"))
        let watch = try images(in: root.appending(path: "Sources/Docs/Watch/Assets.xcassets/AppIcon.appiconset"))

        #expect(Set(shared.map { $0.1.platform ?? $0.1.idiom }) == ["ios", "mac"])
        #expect(watch.map { $0.1.platform ?? $0.1.idiom } == ["watchos"])
        #expect(shared.contains { $0.1.appearances?.first?.value == "dark" })
        for (folder, image) in shared + watch {
            let file = folder.appending(path: try #require(image.filename))
            let source = try #require(CGImageSourceCreateWithURL(file as CFURL, nil))
            let bitmap = try #require(CGImageSourceCreateImageAtIndex(source, 0, nil))
            let points = try #require(Int(image.size.prefix { $0 != "x" }))
            let scale = Int(image.scale?.dropLast() ?? "1") ?? 1
            #expect(bitmap.width == points * scale, "\(file.lastPathComponent)")
            #expect(bitmap.height == points * scale, "\(file.lastPathComponent)")
            let ground = image.appearances == nil ? [238, 122, 43] : [42, 23, 16]
            let corner = try pixel(bitmap, x: 1, y: 1)
            #expect(zip(corner, ground).allSatisfy { abs($0 - $1) <= 2 }, "\(file.lastPathComponent): \(corner)")
        }
    }

    private func images(in folder: URL) throws -> [(URL, Catalog.Image)] {
        let data = try Data(contentsOf: folder.appending(path: "Contents.json"))
        return try JSONDecoder().decode(Catalog.self, from: data).images.map { (folder, $0) }
    }

    private func pixel(_ image: CGImage, x: Int, y: Int) throws -> [Int] {
        var bytes = [UInt8](repeating: 0, count: 4)
        let context = try #require(CGContext(
            data: &bytes, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
            space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
        context.draw(image, in: CGRect(x: -x, y: y + 1 - image.height, width: image.width, height: image.height))
        return bytes.prefix(3).map(Int.init)
    }
}
