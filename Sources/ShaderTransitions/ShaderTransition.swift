import SwiftUI

/// A SwiftUI transition that a Metal shader draws.
///
/// ```swift
/// if isShown {
///     Card()
///         .transition(.dissolve())
/// }
/// ```
///
/// The built-in ones are static functions such as ``SwiftUI/Transition/dissolve(glow:edgeWidth:scale:)``. Make your own
/// with ``init(maxSampleOffset:shader:)``.
///
/// With Reduce Motion turned on, SwiftUI fades the view instead.
public struct ShaderTransition: Transition, Sendable {
    /// How far from its own position a shader reads the view.
    enum Reach: Sendable {
        case fixed(CGSize)
        /// Anywhere in the view.
        case wholeView

        func offset(in size: CGSize) -> CGSize {
            switch self {
            case .fixed(let offset): offset
            case .wholeView: size
            }
        }
    }

    let reach: Reach
    let shader: @Sendable (Double) -> Shader

    nonisolated init(reach: Reach, shader: @escaping @Sendable (Double) -> Shader) {
        self.reach = reach
        self.shader = shader
    }

    /// A transition with a shader of your own.
    ///
    /// ```metal
    /// [[ stitchable ]] half4 fold(float2 position, SwiftUI::Layer layer, float4 bounds, float progress)
    /// ```
    ///
    /// ```swift
    /// let fold = ShaderTransition { progress in
    ///     ShaderLibrary.fold(.boundingRect, .float(progress))
    /// }
    /// ```
    ///
    /// - Parameters:
    ///   - maxSampleOffset: How far from its own position the shader reads the view.
    ///   - shader: Makes the layer effect for a progress. At 0 it has to show the view as it is, and at 1 nothing.
    public nonisolated init(maxSampleOffset: CGSize = .zero, shader: @escaping @Sendable (_ progress: Double) -> Shader) {
        self.init(reach: .fixed(maxSampleOffset), shader: shader)
    }

    public func body(content: Content, phase: TransitionPhase) -> some View {
        content.shaderTransition(self, progress: phase.isIdentity ? 0 : 1)
    }

    public static var properties: TransitionProperties {
        // SwiftUI replaces transitions with motion by a fade when Reduce Motion is on.
        TransitionProperties(hasMotion: true)
    }
}

extension View {
    /// Shows the view partway through a transition, for a transition that follows a drag, a scroll or a slider.
    ///
    /// ```swift
    /// Cover()
    ///     .shaderTransition(.iris(), progress: dragged / height)
    /// ```
    ///
    /// Changes of `progress` can be animated.
    ///
    /// - Parameter progress: 0 shows the view as it is and 1 shows nothing. Values outside are cut off.
    public func shaderTransition(_ transition: ShaderTransition, progress: Double) -> some View {
        modifier(ShaderTransitionEffect(transition: transition, progress: progress))
    }
}

/// Interpolates the progress, because SwiftUI does not animate the arguments of a shader by itself.
struct ShaderTransitionEffect: ViewModifier, Animatable {
    let transition: ShaderTransition
    var progress: Double

    nonisolated var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    func body(content: Content) -> some View {
        let progress = min(max(progress, 0), 1)
        content.visualEffect { [transition] content, geometry in
            content.layerEffect(
                transition.shader(progress),
                maxSampleOffset: transition.reach.offset(in: geometry.size),
                isEnabled: progress > 0
            )
        }
    }
}
