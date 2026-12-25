import SwiftUI

@main
struct PostcardsApp: App {
    var body: some Scene {
        WindowGroup {
            RootView(scene: .current)
        }
    }
}

struct RootView: View {
    enum Tab {
        case effects, cards, comeAndGo
    }

    let scene: ScreenshotScene?
    @State private var tab: Tab

    init(scene: ScreenshotScene?) {
        self.scene = scene
        _tab = State(initialValue: scene == .card ? .cards : .effects)
    }

    var body: some View {
        TabView(selection: $tab) {
            EffectsScreen(progress: scene == nil ? 0 : ScreenshotScene.progress)
                .tabItem { Label("Effects", systemImage: "sparkles") }
                .tag(Tab.effects)
            CardsScreen(pulled: scene == nil ? 0 : ScreenshotScene.progress)
                .tabItem { Label("Cards", systemImage: "rectangle.stack.fill") }
                .tag(Tab.cards)
            ComeAndGoScreen()
                .tabItem { Label("Come and go", systemImage: "eye.fill") }
                .tag(Tab.comeAndGo)
        }
        .tint(Color(red: 0.89, green: 0.32, blue: 0.24))
        .task { await scene?.report() }
    }
}
