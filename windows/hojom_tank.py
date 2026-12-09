import math
import random
import pygame

pygame.init()
WIDTH, HEIGHT = 1000, 700
WINDOW_MIN_SIZE = (800, 560)
windowed_size = (1280, 800)
fullscreen = False
display = pygame.display.set_mode(windowed_size, pygame.RESIZABLE)
pygame.display.set_caption("HÖJOM TANK")
screen = pygame.Surface((WIDTH, HEIGHT))
_icon = pygame.Surface((64, 64), pygame.SRCALPHA)
pygame.draw.rect(_icon, (20, 31, 25), (2, 2, 60, 60), border_radius=13)
pygame.draw.rect(_icon, (91, 151, 75), (16, 17, 32, 36), border_radius=8)
pygame.draw.rect(_icon, (28, 35, 29), (27, 5, 10, 34), border_radius=4)
pygame.draw.ellipse(_icon, (137, 190, 95), (20, 20, 24, 24))
pygame.display.set_icon(_icon)

def mouse_to_game():
    dw, dh = display.get_size()
    scale = min(dw / WIDTH, dh / HEIGHT)
    rw, rh = int(WIDTH * scale), int(HEIGHT * scale)
    ox, oy = (dw - rw) // 2, (dh - rh) // 2
    mx, my = pygame.mouse.get_pos()
    return ((mx - ox) / scale, (my - oy) / scale)

def toggle_fullscreen():
    global display, fullscreen, windowed_size
    if fullscreen:
        display = pygame.display.set_mode(windowed_size, pygame.RESIZABLE)
        fullscreen = False
    else:
        windowed_size = display.get_size()
        display = pygame.display.set_mode((0, 0), pygame.FULLSCREEN)
        fullscreen = True

def present():
    dw, dh = display.get_size()
    scale = min(dw / WIDTH, dh / HEIGHT)
    rw, rh = int(WIDTH * scale), int(HEIGHT * scale)
    scaled = pygame.transform.smoothscale(screen, (rw, rh))
    display.fill((5, 8, 6))
    display.blit(scaled, ((dw - rw) // 2, (dh - rh) // 2))
    pygame.display.flip()
clock = pygame.time.Clock()
FONT = pygame.font.SysFont("arial", 24, bold=True)
BIG = pygame.font.SysFont("arial", 58, bold=True)
SMALL = pygame.font.SysFont("arial", 17)

BG = (39, 57, 43)
GRID = (48, 68, 51)
WHITE = (238, 240, 226)
GOLD = (244, 190, 65)
GREEN = (93, 157, 75)
RED = (191, 69, 57)
BLUE = (77, 139, 190)

def text(value, font, color, pos, center=True):
    surf = font.render(str(value), True, color)
    rect = surf.get_rect(center=pos) if center else surf.get_rect(topleft=pos)
    screen.blit(surf, rect)

def draw_button(label, rect, fill=(35, 48, 38), border=GOLD, font=FONT):
    rect = pygame.Rect(rect)
    pygame.draw.rect(screen, (12, 17, 14), rect.move(0, 4), border_radius=10)
    pygame.draw.rect(screen, fill, rect, border_radius=10)
    pygame.draw.rect(screen, border, rect, 2, border_radius=10)
    text(label, font, WHITE, rect.center)
    return rect

def draw_background():
    screen.fill(BG)
    for x in range(0, WIDTH, 40):
        pygame.draw.line(screen, GRID, (x, 0), (x, HEIGHT), 1)
    for y in range(0, HEIGHT, 40):
        pygame.draw.line(screen, GRID, (0, y), (WIDTH, y), 1)
    # subtle ground markings
    for i in range(18):
        x = (i * 137 + 53) % WIDTH
        y = (i * 89 + 27) % HEIGHT
        pygame.draw.circle(screen, (43, 62, 46), (x, y), 2)

def tank_surface(body, turret, angle, size=1.0):
    w, h = int(48*size), int(58*size)
    surf = pygame.Surface((w+24, h+24), pygame.SRCALPHA)
    cx, cy = surf.get_width()//2, surf.get_height()//2
    # tracks
    pygame.draw.rect(surf, (25, 29, 26), (cx-w//2-5, cy-h//2, 10, h), border_radius=5)
    pygame.draw.rect(surf, (25, 29, 26), (cx+w//2-5, cy-h//2, 10, h), border_radius=5)
    for yy in range(cy-h//2+5, cy+h//2, 10):
        pygame.draw.line(surf, (94, 98, 83), (cx-w//2-4, yy), (cx-w//2+3, yy), 2)
        pygame.draw.line(surf, (94, 98, 83), (cx+w//2-3, yy), (cx+w//2+4, yy), 2)
    pygame.draw.rect(surf, (20, 28, 22), (cx-w//2, cy-h//2+3, w, h-6), border_radius=9)
    pygame.draw.rect(surf, body, (cx-w//2+4, cy-h//2+4, w-8, h-8), border_radius=8)
    rotated = pygame.transform.rotate(surf, angle)
    return rotated

def draw_tank(x, y, angle, body, turret, size=1.0, hull_angle=None):
    if hull_angle is None:
        hull_angle = angle
    shadow = tank_surface((20, 24, 20), (20, 24, 20), hull_angle, size)
    image = tank_surface(body, turret, hull_angle, size)
    screen.blit(shadow, shadow.get_rect(center=(x+4, y+6)))
    screen.blit(image, image.get_rect(center=(x, y)))
    tw = int(70 * size)
    turret_layer = pygame.Surface((tw, tw), pygame.SRCALPHA)
    tc = tw // 2
    pygame.draw.ellipse(turret_layer, (26, 34, 27), (tc-int(17*size), tc-int(18*size), int(34*size), int(36*size)))
    pygame.draw.ellipse(turret_layer, turret, (tc-int(14*size), tc-int(15*size), int(28*size), int(30*size)))
    pygame.draw.rect(turret_layer, (25, 31, 26), (tc-int(4*size), tc-int(34*size), int(8*size), int(38*size)), border_radius=3)
    pygame.draw.rect(turret_layer, (178, 184, 160), (tc-int(2*size), tc-int(33*size), int(4*size), int(29*size)), border_radius=2)
    turret_image = pygame.transform.rotate(turret_layer, angle)
    screen.blit(turret_image, turret_image.get_rect(center=(x, y)))

def circle_hit(x, y, r, rect):
    closest_x = max(rect.left, min(x, rect.right))
    closest_y = max(rect.top, min(y, rect.bottom))
    return (x-closest_x)**2 + (y-closest_y)**2 < r*r

class Tank:
    def __init__(self, x, y, enemy=False):
        self.x, self.y = float(x), float(y)
        self.enemy = enemy
        self.angle = 0 if not enemy else 180
        self.hull_angle = self.angle
        self.hp = 1
        self.cooldown = random.randint(0, 40)
        self.speed = 2.5 if enemy else 3.4
        self.radius = 23

    def update(self, walls, player=None):
        if self.enemy and player:
            dx, dy = player.x-self.x, player.y-self.y
            self.angle = math.degrees(math.atan2(dx, -dy))
            dist = math.hypot(dx, dy)
            if dist > 190:
                self.move(math.sin(math.radians(self.angle))*self.speed,
                          -math.cos(math.radians(self.angle))*self.speed, walls)
            self.cooldown -= 1
            if self.cooldown <= 0 and dist < 520:
                fire(self.x, self.y, self.angle, True)
                self.cooldown = random.randint(65, 110)

    def move(self, dx, dy, walls):
        if abs(dx) + abs(dy) > 0.001:
            self.hull_angle = math.degrees(math.atan2(dx, -dy))
        nx = max(35, min(WIDTH-35, self.x+dx))
        if not any(circle_hit(nx, self.y, self.radius, w) for w in walls):
            self.x = nx
        ny = max(75, min(HEIGHT-35, self.y+dy))
        if not any(circle_hit(self.x, ny, self.radius, w) for w in walls):
            self.y = ny

    def draw(self):
        draw_tank(self.x, self.y, self.angle, (91, 151, 75) if not self.enemy else (166, 76, 60),
                  (126, 183, 96) if not self.enemy else (205, 105, 76),
                  1.0 if not self.enemy else 0.88, self.hull_angle)

class Bullet:
    def __init__(self, x, y, angle, enemy):
        self.x, self.y = x, y
        self.vx = math.sin(math.radians(angle))*8.5
        self.vy = -math.cos(math.radians(angle))*8.5
        self.enemy = enemy
        self.life = 90

    def update(self):
        self.x += self.vx
        self.y += self.vy
        self.life -= 1

def fire(x, y, angle, enemy=False):
    bullets.append(Bullet(x, y, angle, enemy))

def make_level(level):
    walls = [
        pygame.Rect(180, 150, 180, 24), pygame.Rect(640, 150, 180, 24),
        pygame.Rect(180, 510, 180, 24), pygame.Rect(640, 510, 180, 24),
        pygame.Rect(475, 235, 50, 230),
    ]
    crates = []
    for _ in range(min(5+level, 12)):
        for attempt in range(100):
            r = pygame.Rect(random.randint(100, 850), random.randint(110, 580), 42, 42)
            if not any(r.inflate(70,70).colliderect(w) for w in walls) and not r.colliderect(pygame.Rect(440, 550, 120, 100)):
                crates.append(r)
                break
    enemies = [Tank(random.choice([100, 900]), random.randint(120, 570), True) for _ in range(min(2+level, 7))]
    return walls, crates, enemies

def reset():
    global player, bullets, explosions, walls, crates, enemies, score, lives, level, fire_timer
    score, lives, level, fire_timer = 0, 3, 1, 0
    bullets, explosions = [], []
    player = Tank(WIDTH//2, HEIGHT-95)
    walls, crates, enemies = make_level(level)

reset()
state = "menu"
running = True

while running:
    dt = clock.tick(60)
    for event in pygame.event.get():
        if event.type == pygame.QUIT:
            running = False
        if event.type == pygame.VIDEORESIZE and not fullscreen:
            new_size = (max(WINDOW_MIN_SIZE[0], event.w), max(WINDOW_MIN_SIZE[1], event.h))
            if new_size != display.get_size():
                display = pygame.display.set_mode(new_size, pygame.RESIZABLE)
                windowed_size = new_size
        if event.type == pygame.KEYDOWN:
            if event.key == pygame.K_F11:
                toggle_fullscreen()
            if event.key == pygame.K_p and state == "playing":
                state = "paused"
            elif event.key == pygame.K_p and state == "paused":
                state = "playing"
            if event.key == pygame.K_ESCAPE:
                if state == "playing":
                    state = "paused"
                elif state == "paused":
                    state = "playing"
                elif state in ("gameover", "won"):
                    state = "menu"
            if state == "menu" and event.key in (pygame.K_RETURN, pygame.K_SPACE):
                reset()
                state = "playing"
            if state == "playing" and event.key == pygame.K_SPACE:
                fire(player.x, player.y, player.angle)
        if event.type == pygame.MOUSEBUTTONDOWN and event.button == 1:
            mx, my = mouse_to_game()
            if state == "menu":
                if pygame.Rect(350, 475, 300, 58).collidepoint(mx, my):
                    reset()
                    state = "playing"
                elif pygame.Rect(350, 550, 300, 58).collidepoint(mx, my):
                    running = False
            elif state == "playing" and pygame.Rect(925, 5, 68, 54).collidepoint(mx, my):
                state = "paused"
            elif state == "paused":
                if pygame.Rect(350, 330, 300, 54).collidepoint(mx, my):
                    state = "playing"
                elif pygame.Rect(350, 398, 300, 54).collidepoint(mx, my):
                    state = "menu"
                elif pygame.Rect(350, 466, 300, 54).collidepoint(mx, my):
                    running = False
            elif state in ("gameover", "won"):
                if pygame.Rect(350, 420, 300, 54).collidepoint(mx, my):
                    reset()
                    state = "playing"
                elif pygame.Rect(350, 488, 300, 54).collidepoint(mx, my):
                    state = "menu"
                elif pygame.Rect(350, 556, 300, 54).collidepoint(mx, my):
                    running = False

    draw_background()

    if state == "menu":
        # illustrated tank on title screen
        draw_tank(WIDTH//2, 245, 0, GREEN, (137, 190, 95), 1.8)
        text("HÖJOM TANK", BIG, GOLD, (WIDTH//2, 365))
        text("TANK JANGI  •  WINDOWS EDITION", FONT, WHITE, (WIDTH//2, 420))
        draw_button("O‘YINNI BOSHLASH", (350, 475, 300, 58))
        draw_button("CHIQISH", (350, 550, 300, 58), fill=(58, 31, 29), border=RED)
        text("WASD / strelkalar: yurish   •   Sichqoncha: nishonga olish", SMALL, (210, 220, 200), (WIDTH//2, 635))
    elif state in ("playing", "paused"):
        if state == "playing":
            keys = pygame.key.get_pressed()
            dx = (keys[pygame.K_d] or keys[pygame.K_RIGHT]) - (keys[pygame.K_a] or keys[pygame.K_LEFT])
            dy = (keys[pygame.K_s] or keys[pygame.K_DOWN]) - (keys[pygame.K_w] or keys[pygame.K_UP])
            if dx or dy:
                length = math.hypot(dx, dy)
                player.move(dx/length*player.speed, dy/length*player.speed, walls+crates)
            mx, my = mouse_to_game()
            player.angle = math.degrees(math.atan2(mx-player.x, -(my-player.y)))
            mouse = pygame.mouse.get_pressed()
            fire_timer -= 1
            if mouse[0] and fire_timer <= 0:
                fire(player.x, player.y, player.angle)
                fire_timer = 8

        # map objects
        for w in walls:
            pygame.draw.rect(screen, (86, 91, 78), w, border_radius=4)
            pygame.draw.rect(screen, (125, 128, 108), w, 3, border_radius=4)
        for c in crates:
            pygame.draw.rect(screen, (105, 75, 43), c, border_radius=4)
            pygame.draw.rect(screen, (164, 121, 72), c, 3, border_radius=4)
            pygame.draw.line(screen, (66, 49, 32), c.topleft, c.bottomright, 4)
            pygame.draw.line(screen, (66, 49, 32), c.topright, c.bottomleft, 4)

        for enemy in enemies:
            if state == "playing":
                enemy.update(walls+crates, player)
            enemy.draw()
        player.draw()

        for b in bullets[:]:
            if state == "playing":
                b.update()
            hit = False
            if b.life <= 0 or not (0 < b.x < WIDTH and 70 < b.y < HEIGHT):
                bullets.remove(b)
                continue
            for c in crates[:]:
                if c.collidepoint(b.x, b.y):
                    crates.remove(c)
                    bullets.remove(b)
                    explosions.append([b.x,b.y,18])
                    hit = True
                    break
            if hit: continue
            if any(w.collidepoint(b.x,b.y) for w in walls):
                bullets.remove(b)
                continue
            if b.enemy:
                if math.hypot(b.x-player.x,b.y-player.y) < player.radius:
                    bullets.remove(b)
                    lives -= 1
                    explosions.append([player.x,player.y,22])
                    player.x, player.y = WIDTH//2, HEIGHT-95
                    if lives <= 0: state = "gameover"
                    continue
            else:
                target = next((e for e in enemies if math.hypot(b.x-e.x,b.y-e.y) < e.radius), None)
                if target:
                    enemies.remove(target)
                    bullets.remove(b)
                    score += 100
                    explosions.append([target.x,target.y,24])
                    continue
            pygame.draw.circle(screen, (255, 220, 115) if not b.enemy else (255, 130, 95), (int(b.x),int(b.y)), 5)

        for boom in explosions[:]:
            x,y,life = boom
            radius = max(2, 24-life)
            pygame.draw.circle(screen, (245, 170, 55), (int(x),int(y)), radius, 3)
            if state == "playing":
                boom[2] -= 1
            if boom[2] <= 0: explosions.remove(boom)

        if not enemies:
            level += 1
            if level > 5:
                state = "won"
            else:
                walls, crates, enemies = make_level(level)
                player.x, player.y = WIDTH//2, HEIGHT-95
                bullets.clear()

        pygame.draw.rect(screen, (20, 27, 22), (0,0,WIDTH,64))
        text("HÖJOM TANK", FONT, GOLD, (22,18), False)
        text("BALL: "+str(score), FONT, WHITE, (390,18), False)
        text("DARAJA: "+str(level)+"/5", FONT, WHITE, (620,18), False)
        text("JON: "+"♥ "*lives, FONT, (245,95,83), (830,18), False)
        draw_button("Ⅱ", (925, 5, 68, 54), fill=(35, 48, 38), border=GOLD, font=FONT)
        if state == "paused":
            shade = pygame.Surface((WIDTH, HEIGHT), pygame.SRCALPHA)
            shade.fill((0, 0, 0, 175))
            screen.blit(shade, (0, 0))
            text("O‘YIN PAUZADA", BIG, GOLD, (WIDTH//2, 245))
            draw_button("DAVOM ETISH", (350, 330, 300, 54))
            draw_button("BOSH MENYU", (350, 398, 300, 54))
            draw_button("CHIQISH", (350, 466, 300, 54), fill=(58, 31, 29), border=RED)
    else:
        title = "G‘ALABA!" if state == "won" else "O‘YIN TUGADI"
        text(title, BIG, GOLD if state == "won" else RED, (WIDTH//2, 270))
        text("Yakuniy ball: "+str(score), FONT, WHITE, (WIDTH//2, 355))
        draw_button("QAYTA BOSHLASH", (350, 420, 300, 54))
        draw_button("BOSH MENYU", (350, 488, 300, 54))
        draw_button("CHIQISH", (350, 556, 300, 54), fill=(58, 31, 29), border=RED)

    present()

pygame.quit()
