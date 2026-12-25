import ShaderTransitions
import SwiftUI

/// The transitions where they are used most: on views that come and go.
struct ComeAndGoScreen: View {
    @State private var shown: Set<Effect> = Set(Effect.allCases)

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(Effect.allCases) { effect in
                        ZStack {
                            RoundedRectangle(cornerRadius: 20)
                                .strokeBorder(.quaternary, style: StrokeStyle(lineWidth: 2, dash: [6]))
                            if shown.contains(effect) {
                                row(effect)
                                    .transition(effect.transition)
                            }
                        }
                        .frame(height: 88)
                        .contentShape(.rect)
                        .onTapGesture {
                            withAnimation(.easeInOut(duration: 0.9)) { _ = shown.toggle(effect) }
                        }
                    }
                }
                .padding()
                .frame(maxWidth: 640)
                .frame(maxWidth: .infinity)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Come and go")
        }
    }

    private func row(_ effect: Effect) -> some View {
        HStack(spacing: 16) {
            Image(effect.card.rawValue)
                .resizable()
                .scaledToFill()
                .frame(width: 60, height: 60)
                .clipShape(.rect(cornerRadius: 12))
            VStack(alignment: .leading) {
                Text(effect.card.place).font(.headline)
                Text("Leaves with \(effect.title.lowercased())").foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 20))
    }
}

extension Set {
    /// Adds the element, or removes it when it is there. Returns whether it is there now.
    mutating func toggle(_ element: Element) -> Bool {
        if remove(element) != nil { return false }
        insert(element)
        return true
    }
}
