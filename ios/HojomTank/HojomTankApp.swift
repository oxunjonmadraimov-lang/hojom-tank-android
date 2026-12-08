import SwiftUI
import SpriteKit

@main
struct HojomTankApp: App {
    var body: some Scene {
        WindowGroup {
            GameHostView()
                .ignoresSafeArea()
                .preferredColorScheme(.dark)
        }
    }
}

struct GameHostView: View {
    var body: some View {
        GeometryReader { proxy in
            SpriteView(scene: makeScene(size: proxy.size))
                .ignoresSafeArea()
        }
    }

    private func makeScene(size: CGSize) -> SKScene {
        let scene = TankBattleScene(size: size)
        scene.scaleMode = .resizeFill
        return scene
    }
}
