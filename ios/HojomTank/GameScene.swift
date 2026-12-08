import SpriteKit

final class GameScene: SKScene {
    private struct Bullet {
        let node: SKShapeNode
        let velocity: CGVector
        let fromEnemy: Bool
    }

    private var player = SKShapeNode(rectOf: CGSize(width: 42, height: 54), cornerRadius: 9)
    private var enemies: [SKShapeNode] = []
    private var bullets: [Bullet] = []
    private var walls: [SKShapeNode] = []
    private var moveTouch: UITouch?
    private var fireTouch: UITouch?
    private var moveDirection = CGVector.zero
    private var lastShot: TimeInterval = 0
    private var lastEnemyShot: TimeInterval = 0
    private var lastUpdate: TimeInterval = 0
    private var score = 0
    private var lives = 3
    private var level = 1
    private var ended = false
    private let scoreLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
    private let livesLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
    private let titleLabel = SKLabelNode(fontNamed: "AvenirNext-Heavy")

    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 0.08, green: 0.15, blue: 0.13, alpha: 1)
        scaleMode = .resizeFill
        buildArena()
        buildHUD()
        buildPlayer()
        spawnEnemies()
        buildControls()
    }

    private func buildArena() {
        let tile: CGFloat = 42
        let cols = Int(size.width / tile) + 1
        let rows = Int(size.height / tile) + 1
        for row in 0..<rows {
            for col in 0..<cols {
                let cell = SKShapeNode(rectOf: CGSize(width: tile - 1, height: tile - 1))
                cell.fillColor = (row + col).isMultiple(of: 2)
                    ? SKColor(red: 0.17, green: 0.28, blue: 0.22, alpha: 1)
                    : SKColor(red: 0.14, green: 0.24, blue: 0.20, alpha: 1)
                cell.strokeColor = .clear
                cell.position = CGPoint(x: CGFloat(col) * tile + tile/2,
                                        y: CGFloat(row) * tile + tile/2)
                cell.zPosition = -10
                addChild(cell)
            }
        }
        for i in 0..<6 {
            let wall = SKShapeNode(rectOf: CGSize(width: 42, height: 42), cornerRadius: 5)
            wall.fillColor = SKColor(red: 0.58, green: 0.32, blue: 0.18, alpha: 1)
            wall.strokeColor = SKColor(red: 0.91, green: 0.65, blue: 0.39, alpha: 1)
            wall.lineWidth = 2
            wall.position = CGPoint(x: size.width * (0.36 + CGFloat(i % 3) * 0.12),
                                    y: size.height * (0.48 + CGFloat(i / 3) * 0.22))
            wall.zPosition = 1
            wall.name = "wall"
            addChild(wall)
            walls.append(wall)
        }
    }

    private func buildHUD() {
        titleLabel.text = "HÖJOM TANK"
        titleLabel.fontSize = 18
        titleLabel.horizontalAlignmentMode = .left
        titleLabel.position = CGPoint(x: 18, y: size.height - 30)
        titleLabel.zPosition = 20
        addChild(titleLabel)

        scoreLabel.fontSize = 13
        scoreLabel.horizontalAlignmentMode = .left
        scoreLabel.position = CGPoint(x: 18, y: size.height - 51)
        scoreLabel.zPosition = 20
        addChild(scoreLabel)
        livesLabel.fontSize = 13
        livesLabel.horizontalAlignmentMode = .right
        livesLabel.position = CGPoint(x: size.width - 18, y: size.height - 30)
        livesLabel.zPosition = 20
        addChild(livesLabel)
        refreshHUD()
    }

    private func refreshHUD() {
        scoreLabel.text = "BALL: \(score)   BOSQICH: \(level)"
        livesLabel.text = "HAYOT: \(lives)"
    }

    private func buildPlayer() {
        player.fillColor = SKColor(red: 0.25, green: 0.76, blue: 0.36, alpha: 1)
        player.strokeColor = .white
        player.lineWidth = 1.5
        player.position = CGPoint(x: size.width * 0.18, y: size.height * 0.52)
        player.zPosition = 5
        player.name = "player"
        let turret = SKShapeNode(rectOf: CGSize(width: 7, height: 29), cornerRadius: 3)
        turret.fillColor = .darkGray
        turret.strokeColor = .clear
        turret.position = CGPoint(x: 0, y: 28)
        turret.name = "turret"
        player.addChild(turret)
        let dome = SKShapeNode(circleOfRadius: 9)
        dome.fillColor = SKColor(red: 0.55, green: 0.9, blue: 0.55, alpha: 1)
        dome.strokeColor = .darkGray
        player.addChild(dome)
        addChild(player)
    }

    private func makeTank(at point: CGPoint, enemy: Bool) -> SKShapeNode {
        let tank = SKShapeNode(rectOf: CGSize(width: 42, height: 54), cornerRadius: 9)
        tank.fillColor = enemy ? .systemRed : .systemGreen
        tank.strokeColor = SKColor(white: 0.9, alpha: 1)
        tank.lineWidth = 1.5
        tank.position = point
        tank.zPosition = 5
        tank.name = enemy ? "enemy" : "player"
        let barrel = SKShapeNode(rectOf: CGSize(width: 7, height: 27), cornerRadius: 3)
        barrel.fillColor = .darkGray
        barrel.strokeColor = .clear
        barrel.position = CGPoint(x: 0, y: 26)
        tank.addChild(barrel)
        let dome = SKShapeNode(circleOfRadius: 9)
        dome.fillColor = enemy ? .systemPink : .green
        dome.strokeColor = .darkGray
        tank.addChild(dome)
        return tank
    }

    private func spawnEnemies() {
        for enemy in enemies { enemy.removeFromParent() }
        enemies.removeAll()
        let count = min(2 + level, 6)
        for i in 0..<count {
            let enemy = makeTank(at: CGPoint(x: size.width * 0.72 + CGFloat(i % 2) * 54,
                                               y: size.height * (0.25 + CGFloat(i / 2) * 0.2)),
                                 enemy: true)
            addChild(enemy)
            enemies.append(enemy)
        }
    }

    private func buildControls() {
        let baseY: CGFloat = 76
        let positions: [(String, CGPoint)] = [
            ("◀", CGPoint(x: 52, y: baseY)), ("▶", CGPoint(x: 148, y: baseY)),
            ("▲", CGPoint(x: 100, y: baseY + 48)), ("▼", CGPoint(x: 100, y: baseY - 48))
        ]
        for (symbol, point) in positions {
            let button = SKShapeNode(circleOfRadius: 29)
            button.fillColor = SKColor(white: 0.35, alpha: 0.85)
            button.strokeColor = .white
            button.lineWidth = 1.5
            button.position = point
            button.zPosition = 30
            button.name = "move"
            let label = SKLabelNode(text: symbol)
            label.fontName = "AvenirNext-Bold"
            label.fontSize = 23
            label.verticalAlignmentMode = .center
            label.fontColor = .white
            button.addChild(label)
            addChild(button)
        }
        let fire = SKShapeNode(circleOfRadius: 43)
        fire.fillColor = SKColor(red: 0.78, green: 0.16, blue: 0.13, alpha: 0.95)
        fire.strokeColor = .white
        fire.lineWidth = 2
        fire.position = CGPoint(x: size.width - 72, y: baseY)
        fire.zPosition = 30
        fire.name = "fire"
        let fireLabel = SKLabelNode(text: "OTISH")
        fireLabel.fontName = "AvenirNext-Bold"
        fireLabel.fontSize = 14
        fireLabel.verticalAlignmentMode = .center
        fireLabel.fontColor = .white
        fire.addChild(fireLabel)
        addChild(fire)
    }

    private func shoot(from tank: SKNode, enemy: Bool, now: TimeInterval) {
        let angle = tank.zRotation + .pi / 2
        let start = CGPoint(x: tank.position.x + cos(angle) * 30,
                            y: tank.position.y + sin(angle) * 30)
        let bullet = SKShapeNode(circleOfRadius: 5)
        bullet.fillColor = enemy ? .systemOrange : .white
        bullet.strokeColor = .clear
        bullet.glowWidth = 5
        bullet.position = start
        bullet.zPosition = 10
        addChild(bullet)
        bullets.append(Bullet(node: bullet,
                              velocity: CGVector(dx: cos(angle) * 520, dy: sin(angle) * 520),
                              fromEnemy: enemy))
        if enemy { lastEnemyShot = now } else { lastShot = now }
    }

    override func update(_ currentTime: TimeInterval) {
        let dt = CGFloat(min(currentTime - (lastUpdate == 0 ? currentTime : lastUpdate), 1.0/30.0))
        lastUpdate = currentTime
        guard !ended else { return }

        if moveDirection != .zero {
            player.position.x += moveDirection.dx * 190 * dt
            player.position.y += moveDirection.dy * 190 * dt
            player.position.x = min(max(24, player.position.x), size.width - 24)
            player.position.y = min(max(100, player.position.y), size.height - 28)
            player.zRotation = atan2(moveDirection.dy, moveDirection.dx) - .pi/2
        }
        if fireTouch != nil && currentTime - lastShot >= 0.12 {
            shoot(from: player, enemy: false, now: currentTime)
        }
        if currentTime - lastEnemyShot > 1.1, let enemy = enemies.randomElement() {
            shoot(from: enemy, enemy: true, now: currentTime)
        }

        for bullet in bullets {
            bullet.node.position.x += bullet.velocity.dx * dt
            bullet.node.position.y += bullet.velocity.dy * dt
        }
        bullets.removeAll { bullet in
            let out = abs(bullet.node.position.x) > size.width + 20 ||
                      abs(bullet.node.position.y) > size.height + 20
            if out { bullet.node.removeFromParent() }
            return out
        }
        for bullet in bullets where !bullet.fromEnemy {
            if let hit = enemies.first(where: { $0.frame.insetBy(dx: -5, dy: -5).contains(bullet.node.position) }) {
                hit.removeFromParent()
                enemies.removeAll { $0 === hit }
                bullet.node.removeFromParent()
                bullets.removeAll { $0.node === bullet.node }
                score += 10
                refreshHUD()
                break
            }
        }
        for bullet in bullets where bullet.fromEnemy {
            if player.frame.insetBy(dx: -5, dy: -5).contains(bullet.node.position) {
                bullet.node.removeFromParent()
                bullets.removeAll { $0.node === bullet.node }
                lives -= 1
                refreshHUD()
                if lives <= 0 { showEnd("O‘YIN TUGADI") }
                break
            }
        }
        if enemies.isEmpty && !ended {
            if level >= 5 { showEnd("G‘ALABA!") }
            else { level += 1; spawnEnemies(); refreshHUD() }
        }
    }

    private func showEnd(_ message: String) {
        ended = true
        let overlay = SKLabelNode(text: message + " — qayta boshlash uchun bosing")
        overlay.fontName = "AvenirNext-Bold"
        overlay.fontSize = 18
        overlay.position = CGPoint(x: size.width/2, y: size.height/2)
        overlay.zPosition = 100
        overlay.name = "restart"
        addChild(overlay)
    }

    private func direction(for point: CGPoint) -> CGVector {
        if point.y > 110 { return CGVector(dx: 0, dy: 1) }
        if point.y < 35 { return CGVector(dx: 0, dy: -1) }
        return point.x < 100 ? CGVector(dx: -1, dy: 0) : CGVector(dx: 1, dy: 0)
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches {
            let point = touch.location(in: self)
            if ended {
                removeAllChildren()
                enemies.removeAll(); bullets.removeAll(); walls.removeAll()
                score = 0; lives = 3; level = 1; ended = false
                didMove(to: view!)
                return
            }
            if point.x > size.width - 125 && point.y < 135 {
                fireTouch = touch
            } else if point.x < 205 && point.y < 165 {
                moveTouch = touch
                moveDirection = direction(for: point)
            }
        }
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches where touch === moveTouch {
            moveDirection = direction(for: touch.location(in: self))
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches {
            if touch === moveTouch { moveTouch = nil; moveDirection = .zero }
            if touch === fireTouch { fireTouch = nil }
        }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        touchesEnded(touches, with: event)
    }
}
