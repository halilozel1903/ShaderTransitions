import SwiftUI

extension Transition where Self == ShaderTransition {
    /// Burns away in the shape of clouds, with a glowing edge.
    ///
    /// - Parameters:
    ///   - glow: The color of the edge. Use `.clear` for none.
    ///   - edgeWidth: How much of the view glows at once, from 0 to 1.
    ///   - scale: The size of the holes, in points.
    public nonisolated static func dissolve(glow: Color = .orange, edgeWidth: Double = 0.14, scale: CGFloat = 46) -> ShaderTransition {
        ShaderTransition { progress in
            effect("st_dissolve", progress, .float(max(scale, 1)), .float(max(edgeWidth, 0.001)), .color(glow))
        }
    }

    /// A ring runs outward like a drop in water, and takes the view with it.
    ///
    /// - Parameters:
    ///   - anchor: Where the drop falls.
    ///   - amplitude: How far the ring moves things, in points.
    ///   - wavelength: The distance between two rings, in points.
    public nonisolated static func ripple(from anchor: UnitPoint = .center, amplitude: CGFloat = 18, wavelength: CGFloat = 54) -> ShaderTransition {
        ShaderTransition(maxSampleOffset: CGSize(width: amplitude, height: amplitude)) { progress in
            effect("st_ripple", progress, .float2(anchor.x, anchor.y), .float(amplitude), .float(max(wavelength, 1)))
        }
    }

    /// Turns into blocks that grow, and then drop out one by one.
    ///
    /// - Parameter blockSize: The size of the largest blocks, in points.
    public nonisolated static func pixelate(blockSize: CGFloat = 40) -> ShaderTransition {
        ShaderTransition(maxSampleOffset: CGSize(width: blockSize, height: blockSize)) { progress in
            effect("st_pixelate", progress, .float(max(blockSize, 1)))
        }
    }

    /// Turns around a point and goes down it, like water in a drain.
    ///
    /// - Parameters:
    ///   - anchor: Where the drain is.
    ///   - turns: How often the middle turns. Negative values turn the other way.
    public nonisolated static func swirl(around anchor: UnitPoint = .center, turns: Double = 1) -> ShaderTransition {
        ShaderTransition(reach: .wholeView) { progress in
            effect("st_swirl", progress, .float2(anchor.x, anchor.y), .float(turns))
        }
    }

    /// Tears into bands that jump sideways with their colors apart, like a bad signal.
    ///
    /// The bands jump from place to place. Don't use it for something that people see all the time, and keep it short.
    ///
    /// - Parameters:
    ///   - strength: How far the bands jump, in points.
    ///   - bandHeight: The height of a band, in points.
    public nonisolated static func glitch(strength: CGFloat = 46, bandHeight: CGFloat = 22) -> ShaderTransition {
        ShaderTransition(maxSampleOffset: CGSize(width: strength * 2, height: 0)) { progress in
            effect("st_glitch", progress, .float(strength), .float(max(bandHeight, 1)))
        }
    }

    /// Closes to a point in a circle, like the end of an old film.
    ///
    /// - Parameters:
    ///   - anchor: Where the circle closes.
    ///   - softness: How soft the edge is, in points.
    ///   - ringWidth: The width of a ring along the edge, in points.
    ///   - ringColor: The color of the ring.
    public nonisolated static func iris(
        to anchor: UnitPoint = .center,
        softness: CGFloat = 1,
        ringWidth: CGFloat = 0,
        ringColor: Color = .white
    ) -> ShaderTransition {
        ShaderTransition { progress in
            effect(
                "st_iris", progress, .float2(anchor.x, anchor.y), .float(max(softness, 0.5)), .float(max(ringWidth, 0)), .color(ringColor)
            )
        }
    }

    /// Turns away in slats, one after the other.
    ///
    /// - Parameters:
    ///   - count: The number of slats.
    ///   - angle: The way from the first slat to the last. Zero goes to the right, 90 degrees goes down.
    public nonisolated static func blinds(count: Int = 7, angle: Angle = .zero) -> ShaderTransition {
        ShaderTransition(reach: .wholeView) { progress in
            effect("st_blinds", progress, .float(Double(max(count, 1))), direction(angle))
        }
    }

    /// Is washed off by a wave from one side.
    ///
    /// - Parameters:
    ///   - angle: The way the wave runs. Zero runs to the right, 90 degrees runs down.
    ///   - amplitude: The height of the swell along the front, in points.
    ///   - wavelength: The length of the swell along the front, in points.
    public nonisolated static func wave(angle: Angle = .zero, amplitude: CGFloat = 16, wavelength: CGFloat = 190) -> ShaderTransition {
        ShaderTransition(maxSampleOffset: CGSize(width: amplitude * 1.6, height: amplitude * 1.6)) { progress in
            effect("st_wave", progress, direction(angle), .float(max(amplitude, 0.1)), .float(max(wavelength, 1)))
        }
    }
}

private func direction(_ angle: Angle) -> Shader.Argument {
    .float2(cos(angle.radians), sin(angle.radians))
}

/// A shader of this package. All of them start with the bounds and the progress.
private func effect(_ name: String, _ progress: Double, _ arguments: Shader.Argument...) -> Shader {
    let function = ShaderFunction(library: .bundle(.module), name: name)
    return Shader(function: function, arguments: [.boundingRect, .float(progress)] + arguments)
}
