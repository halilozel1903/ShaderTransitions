import ShaderTransitions
import SwiftUI

/// All transitions at the same moment, moved by one slider or by a tap.
struct EffectsScreen: View {
    @State private var progress: Double
    @Environment(\.horizontalSizeClass) private var sizeClass

    init(progress: Double) {
        _progress = State(initialValue: progress)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: Array(repeating: GridItem(spacing: 16), count: sizeClass == .regular ? 4 : 2), spacing: 20) {
                    ForEach(Effect.allCases) { effect in
                        VStack(alignment: .leading, spacing: 8) {
                            ZStack {
                                PostcardView(card: effect.card.next)
                                PostcardView(card: effect.card)
                                    .shaderTransition(effect.transition, progress: progress)
                            }
                            .clipShape(.rect(cornerRadius: 16))
                            Text(effect.title)
                                .font(.headline)
                        }
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Effects")
            .safeAreaInset(edge: .bottom) { controls }
        }
    }

    private var controls: some View {
        HStack(spacing: 16) {
            Button {
                withAnimation(.easeInOut(duration: 1.6)) { progress = progress < 0.5 ? 1 : 0 }
            } label: {
                Image(systemName: "play.fill")
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel("Play")
            Slider(value: $progress)
                .accessibilityLabel("Progress")
            Text(progress, format: .percent.precision(.fractionLength(0)))
                .monospacedDigit()
                .frame(width: 52, alignment: .trailing)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
        .frame(maxWidth: 560)
        .background(.regularMaterial, in: .capsule)
        .padding()
    }
}
