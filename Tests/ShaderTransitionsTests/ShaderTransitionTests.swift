import CoreGraphics
import SwiftUI
import Testing
@testable import ShaderTransitions

/// Every built-in transition by name.
let builtIn: [(name: String, transition: ShaderTransition)] = [
    ("dissolve", .dissolve()),
    ("ripple", .ripple()),
    ("pixelate", .pixelate()),
    ("swirl", .swirl()),
    ("glitch", .glitch()),
    ("iris", .iris(ringWidth: 6)),
    ("blinds", .blinds()),
    ("wave", .wave()),
]

@Suite("Built-in transitions", .serialized)
struct ShaderTransitionTests {
    /// A picture stays empty when its shader takes too long to compile, which happens on a busy machine. So all of them are
    /// compiled first.
    init() async throws {
        guard #available(iOS 18, macOS 15, *) else { return }
        for (_, transition) in builtIn {
            try await transition.shader(0.5).compile(as: .layerEffect)
        }
    }

    /// Fails when a shader is missing from the library or takes other arguments than it is given.
    @available(iOS 18, macOS 15, *)
    @Test("The shader compiles with its arguments", arguments: builtIn.map(\.name))
    func compiles(name: String) async throws {
        let transition = try #require(builtIn.first { $0.name == name }?.transition)
        try await transition.shader(0.5).compile(as: .layerEffect)
    }

    @Test("Shows everything at 0, nothing at 1 and something in between", arguments: builtIn.map(\.name))
    @MainActor
    func startsAndEnds(name: String) throws {
        let transition = try #require(builtIn.first { $0.name == name }?.transition)
        #expect(try visibleShare(of: transition, at: 0) == 1)
        #expect(try visibleShare(of: transition, at: 1) == 0)
        let middle = try visibleShare(of: transition, at: 0.5)
        #expect(middle > 0.02 && middle < 0.98, "\(name) shows \(middle) of the view halfway")
    }

    @Test("The first frame looks like the view itself", arguments: builtIn.map(\.name))
    @MainActor
    func startsUnchanged(name: String) throws {
        let transition = try #require(builtIn.first { $0.name == name }?.transition)
        let plain = try pixels(of: Picture())
        let started = try pixels(of: Picture().shaderTransition(transition, progress: 0.000_1))
        let difference = zip(plain, started).map { abs(Int($0) - Int($1)) }.reduce(0, +)
        #expect(Double(difference) / Double(plain.count) < 1.5)
    }

    @Test("Progress outside 0 to 1 is cut off")
    @MainActor
    func cutsOff() throws {
        #expect(try visibleShare(of: .iris(), at: -3) == 1)
        #expect(try visibleShare(of: .iris(), at: 4) == 0)
    }

    @Test("The progress can be animated")
    @MainActor
    func animates() {
        var effect = ShaderTransitionEffect(transition: .iris(), progress: 0.2)
        effect.animatableData = 0.7
        #expect(effect.progress == 0.7)
    }

    /// The share of pixels that are not transparent.
    @MainActor
    private func visibleShare(of transition: ShaderTransition, at progress: Double) throws -> Double {
        let bytes = try pixels(of: Picture().shaderTransition(transition, progress: progress))
        let alphas = stride(from: 3, to: bytes.count, by: 4).map { bytes[$0] }
        return Double(alphas.count { $0 > 8 }) / Double(alphas.count)
    }

    /// Draws a view and returns its pixels as RGBA.
    @MainActor
    private func pixels(of view: some View) throws -> [UInt8] {
        // The first picture prepares the shader, and may come out empty on a slow machine.
        _ = ImageRenderer(content: view).cgImage
        let renderer = ImageRenderer(content: view)
        renderer.scale = 1
        let image = try #require(renderer.cgImage)
        var bytes = [UInt8](repeating: 0, count: image.width * image.height * 4)
        let drawn = bytes.withUnsafeMutableBytes { buffer in
            let context = CGContext(
                data: buffer.baseAddress, width: image.width, height: image.height, bitsPerComponent: 8, bytesPerRow: image.width * 4,
                space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            )
            context?.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
            return context != nil
        }
        try #require(drawn)
        return bytes
    }
}

/// Four colors that fill the frame.
private struct Picture: View {
    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                Color.red
                Color.green
            }
            HStack(spacing: 0) {
                Color.blue
                Color.yellow
            }
        }
        .frame(width: 180, height: 240)
    }
}
