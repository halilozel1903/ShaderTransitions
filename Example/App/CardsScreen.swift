import ShaderTransitions
import SwiftUI

/// A stack of postcards. Tap for the next one, or pull the top one away and let go.
struct CardsScreen: View {
    @State private var card: Postcard
    @State private var effect: Effect
    /// How far the top card has been pulled away.
    @State private var pulled: Double

    init(card: Postcard = .lighthouse, effect: Effect = .dissolve, pulled: Double = 0) {
        _card = State(initialValue: card)
        _effect = State(initialValue: effect)
        _pulled = State(initialValue: pulled)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                ZStack {
                    PostcardView(card: card.next)
                    PostcardView(card: card)
                        .shaderTransition(effect.transition, progress: pulled)
                        // A new view for every card, so that the next one starts in full.
                        .id(card)
                }
                .clipShape(.rect(cornerRadius: 28))
                .shadow(color: .black.opacity(0.2), radius: 24, y: 12)
                .frame(maxWidth: 520)
                .onTapGesture(perform: next)
                .gesture(pull)
                .accessibilityAddTraits(.isButton)
                .accessibilityAction(perform: next)

                VStack(spacing: 4) {
                    Text(pulled < 0.5 ? card.place : card.next.place)
                        .font(.title2.bold())
                    Text("Tap for the next card, or drag to pull it away")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                ScrollViewReader { scroll in
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach(Effect.allCases) { item in
                                Button(item.title) { effect = item }
                                    .buttonStyle(.bordered)
                                    .buttonBorderShape(.capsule)
                                    .tint(item == effect ? .accentColor : .secondary)
                                    .id(item)
                            }
                        }
                        .padding(.horizontal)
                    }
                    .onAppear { scroll.scrollTo(effect, anchor: .center) }
                }
            }
            .padding(.vertical)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Cards")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var pull: some Gesture {
        DragGesture()
            .onChanged { pulled = min(max(abs($0.translation.width) / 300, 0), 1) }
            .onEnded { value in
                if abs(value.predictedEndTranslation.width) > 180 {
                    next()
                } else {
                    withAnimation(.easeOut(duration: 0.4)) { pulled = 0 }
                }
            }
    }

    private func next() {
        withAnimation(.easeInOut(duration: 1.2 * (1 - pulled))) {
            pulled = 1
        } completion: {
            card = card.next
            pulled = 0
        }
    }
}
