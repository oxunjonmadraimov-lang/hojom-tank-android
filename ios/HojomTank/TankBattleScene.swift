import SpriteKit
import UIKit

final class TankBattleScene: SKScene {
    private struct Bullet {
        let node: SKShapeNode
        let velocity: CGVector
        let enemy: Bool
    }

    private var player = SKShapeNode()
    private var enemies: [SKShapeNode] = []
    private var bullets: [Bullet] = []
    private var walls: [CGRect] = []
    private var score = 0
    private var level = 1
    private var lives = 3
    private var direction = 1
    private var firing = false
    private var lastShot: TimeInterval = 0
    private var lastEnemyShot: TimeInterval = 0
    private var lastUpdate: TimeInterval = 0
    private var moveTouch: UITouch?
    private var fireTouch: UITouch?
    private var moveVector = CGVector.zero
    private var hud = SKLabelNode(fontNamed: "AvenirNext-Bold")
    private var message = SKLabelNode(fontNamed: "AvenirNext-Bold")
    private let fireCooldown: TimeInterval = 0.12

    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 0.10, green: 0.17, blue: 0.14, alpha: 1)
        physicsWorld.gravity = .zero
        buildArena()
        buildHUD()
        spawnPlayer()
        spawnEnemies()
        buildControls()
    }

    private func buildArena() {
        let tile = SKShapeNode(rectOf: CGSize(width: 42, height: 42))
        for x in stride(from: 0, through: Int(size.width) + 42, by: 42) {
            for y in stride(from: 0, through: Int(size.height) + 42, by: 42) {
                let t = tile.copy() as! SKShapeNode
                t.position = CGPoint(x: x, y: y)
                t.fillColor = ((x / 42 + y / 42) % 2 == 0)
                    ? SKColor(red: 0.17, green: 0.27, blue: 0.21, alpha: 1)
                    : SKColor(red: 0.14, green: 0.23, blue: 0.19, alpha: 1)
                t.strokeColor = .clear
                t.zPosition = -20
                addChild(t)
            }
        }
        let cell = min(size.width, size.height) / 12
        for i in 0..<6 {
            let x = size.width * (0.34 + CGFloat(i % 3) * 0.12)
            let y = size.height * (0.25 + CGFloat(i / 3) * 0.42)
            let rect = CGRect(x: x, y: y, width: cell, height: cell)
            walls.append(rect)
            let wall = SKShapeNode(rect: rect, cornerRadius: 5)
            wall.fillColor = SKColor(red: 0.55, green: 0.34, blue: 0.20, alpha: 1)
            wall.strokeColor = SKColor(red: 0.88, green: 0.65, blue: 0.39, alpha: 1)
            wall.lineWidth = 3
            wall.zPosition = 2
            wall.shadowed = true
            addChild(wall)
        }
    }

    private func buildHUD() {
        hud.fontSize = 19
        hud.fontColor = .white
        hud.horizontalAlignmentMode = .left
        hud.position = CGPoint(x: 22, y: size.height - 42)
        hud.zPosition = 50
        addChild(hud)
        refreshHUD()
        message.fontSize = 30
        message.fontColor = .white
        message.position = CGPoint(x: size.width / 2, y: size.height / 2)
        message.zPosition = 100
        addChild(message)
    }

    private func refreshHUD() {
        hud.text = "HÖJOM TANK     BALL: \(score)     HAYOT: \(lives)     BOSQICH: \(level)"
    }

    private func spawnPlayer() {
        player = makeTank(color: SKColor(red: 0.25, green: 0.75, blue: 0.36, alpha: 1))
        player.position = CGPoint(x: size.width * 0.18, y: size.height * 0.52)
        player.zPosition = 10
        addChild(player)
    }

    private func spawnEnemies() {
        enemies.forEach { $0.removeFromParent() }
        enemies.removeAll()
        for i in 0..<min(2 + level, 6) {
            let enemy = makeTank(color: SKColor(red: 0.83, green: 0.25, blue: 0.22, alpha: 1))
            enemy.position = CGPoint(x: size.width * 0.72 + CGFloat(i % 2) * 55,
                                     y: size.height * (0.25 + CGFloat(i / 2) * 0.22))
            enemy.zPosition = 10
            addChild(enemy)
            enemies.append(enemy)
        }
    }

    private func makeTank(color: SKColor) -> SKShapeNode {
        let tank = SKShapeNode(rectOf: CGSize(width: 39, height: 34), cornerRadius: 7)
        tank.fillColor = color
        tank.strokeColor = color.withAlphaComponent(0.65)
        tank.lineWidth = 5
        tank.glowWidth = 2
        let turret = SKShapeNode(circleOfRadius: 8)
        turret.fillColor = color.withAlphaComponent(0.9)
        turret.strokeColor = .white.withAlphaComponent(0.35)
        turret.position = .zero
        tank.addChild(turret)
        let barrel = SKShapeNode(rectOf: CGSize(width: 7, height: 27), cornerRadius: 3)
        barrel.fillColor = .lightGray
        barrel.strokeColor = .clear
        barrel.position = CGPoint(x: 0, y: 24)
        tank.addChild(barrel)
        for x: CGFloat in [-17, 17] {
            let track = SKShapeNode(rectOf: CGSize(width: 7, height: 31), cornerRadius: 3)
            track.fillColor = SKColor(white: 0.12, alpha: 1)
            track.strokeColor = .gray
            track.position.x = x
            tank.addChild(track)
        }
        return tank
    }

    private func buildControls() {
        let base = SKShapeNode(circleOfRadius: 43)
        base.fillColor = SKColor(white: 0.25, alpha: 0.8)
        base.strokeColor = .white.withAlphaComponent(0.65)
        base.position = CGPoint(x: 110, y: 100)
        base.zPosition = 60
        addChild(base)
        let arrows = [("▲", CGPoint(x: 110, y: 153)), ("▼", CGPoint(x: 110, y: 47)),
                      ("‹", CGPoint(x: 58, y: 100)), ("›", CGPoint(x: 162, y: 100))]
        for (symbol, point) in arrows {
            let label = SKLabelNode(fontNamed: "AvenirNext-Bold")
            label.text = symbol
            label.fontSize = 30
            label.position = point
            label.zPosition = 61
            addChild(label)
        }
        let fire = SKShapeNode(circleOfRadius: 55)
        fire.fillColor = SKColor(red: 0.72, green: 0.12, blue: 0.14, alpha: 0.9)
        fire.strokeColor = .white.withAlphaComponent(0.7)
        fire.position = CGPoint(x: size.width - 86, y: 100)
        fire.zPosition = 60
        fire.name = "fire"
        addChild(fire)
        let label = SKLabelNode(fontNamed: "AvenirNext-Bold")
        label.text = "OTISH"
        label.fontSize = 18
        label.verticalAlignmentMode = .center
        label.position = fire.position
        label.zPosition = 61
        label.name = "fire"
        addChild(label)
    }

    private func shoot(from tank: SKNode, enemy: Bool) {
        let angle = tank.zRotation
        let dx = sin(angle)
        let dy = cos(angle)
        let bullet = SKShapeNode(circleOfRadius: 5)
        bullet.fillColor = enemy ? .orange : .white
        bullet.strokeColor = .clear
        bullet.glowWidth = 8
        bullet.position = CGPoint(x: tank.position.x + dx * 30, y: tank.position.y + dy * 30)
        bullet.zPosition = 20
        addChild(bullet)
        bullets.append(Bullet(node: bullet, velocity: CGVector(dx: dx * 600, dy: dy * 600), enemy: enemy))
    }

    private func setDirection(_ value: Int) {
        direction = value
        player.zRotation = CGFloat(value) * .pi / 2
        let angles: [CGFloat] = [0, .pi / 2, .pi, -.pi / 2]
        player.zRotation = angles[value]
    }

    private func controlMove(at point: CGPoint) {
        let center = CGPoint(x: 110, y: 100)
        let dx = point.x - center.x
        let dy = point.y - center.y
        if abs(dx) > abs(dy) { setDirection(dx > 0 ? 1 : 3) }
        else { setDirection(dy > 0 ? 0 : 2) }
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches {
            let point = touch.location(in: self)
            if point.x > size.width - 155 && point.y < 175 {
                fireTouch = touch
                firing = true
            } else if point.x < 220 && point.y < 210 {
                moveTouch = touch
                controlMove(at: point)
            } else if !message.text!.isEmpty {
                restart()
            }
        }
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches where touch === moveTouch {
            controlMove(at: touch.location(in: self))
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches {
            if touch === moveTouch { moveTouch = nil }
            if touch === fireTouch { fireTouch = nil; firing = false }
        }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        touchesEnded(touches, with: event)
    }

    override func update(_ currentTime: TimeInterval) {
        let dt = min(0.04, currentTime - (lastUpdate == 0 ? currentTime : lastUpdate))
        lastUpdate = currentTime
        guard message.text?.isEmpty != false else { return }
        let speed: CGFloat = 190 * CGFloat(dt)
        switch direction {
        case 0: player.position.y += speed
        case 1: player.position.x += speed
        case 2: player.position.y -= speed
        default: player.position.x -= speed
        }
        player.position.x = min(max(24, player.position.x), size.width - 24)
        player.position.y = min(max(190, player.position.y), size.height - 35)

        if firing && currentTime - lastShot >= fireCooldown {
            shoot(from: player, enemy: false)
            lastShot = currentTime
        }
        if currentTime - lastEnemyShot > 1.0 {
            for enemy in enemies { shoot(from: enemy, enemy: true) }
            lastEnemyShot = currentTime
        }

        for bullet in bullets {
            bullet.node.position.x += bullet.velocity.dx * CGFloat(dt)
            bullet.node.position.y += bullet.velocity.dy * CGFloat(dt)
        }
        checkHits()
    }

    private func checkHits() {
        for bullet in bullets {
            if walls.contains(where: { $0.contains(bullet.node.position) }) ||
                abs(bullet.node.position.x) > size.width || abs(bullet.node.position.y) > size.height {
                bullet.node.removeFromParent()
                continue
            }
            if bullet.enemy {
                if hypot(bullet.node.position.x - player.position.x,
                         bullet.node.position.y - player.position.y) < 25 {
                    bullet.node.removeFromParent()
                    lives -= 1
                    refreshHUD()
                    if lives <= 0 { finish("O‘YIN TUGADI") }
                }
            } else if let target = enemies.first(where: {
                hypot($0.position.x - bullet.node.position.x,
                      $0.position.y - bullet.node.position.y) < 28
            }) {
                target.removeFromParent()
                enemies.removeAll { $0 === target }
                bullet.node.removeFromParent()
                score += 10
                refreshHUD()
                if enemies.isEmpty {
                    if level == 5 { finish("G‘ALABA!") }
                    else { level += 1; spawnEnemies(); refreshHUD() }
                }
            }
        }
        bullets.removeAll { $0.node.parent == nil }
    }

    private func finish(_ text: String) {
        message.text = text + "\nQayta boshlash uchun bosing"
    }

    private func restart() {
        message.text = ""
        score = 0
        level = 1
        lives = 3
        bullets.forEach { $0.node.removeFromParent() }
        bullets.removeAll()
        player.removeFromParent()
        spawnPlayer()
        spawnEnemies()
        refreshHUD()
    }
}
