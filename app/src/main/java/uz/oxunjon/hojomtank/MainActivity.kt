package uz.oxunjon.hojomtank

import android.app.Activity
import android.os.Bundle
import android.view.MotionEvent
import android.view.View
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.RectF
import kotlin.math.*

class MainActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.decorView.systemUiVisibility = (View.SYSTEM_UI_FLAG_FULLSCREEN or View.SYSTEM_UI_FLAG_HIDE_NAVIGATION or View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY)
        setContentView(GameView(this))
    }
}

private data class Bullet(var x: Float, var y: Float, var vx: Float, var vy: Float, var enemy: Boolean)
private data class Tank(var x: Float, var y: Float, var dir: Int, var hp: Int = 1, var cooldown: Long = 0L)

class GameView(activity: Activity) : View(activity) {
    private val p = Paint(Paint.ANTI_ALIAS_FLAG)
    private val bullets = mutableListOf<Bullet>()
    private val enemies = mutableListOf<Tank>()
    private val walls = mutableListOf<RectF>()
    private var player = Tank(150f, 300f, 1, 3)
    private var score = 0
    private var level = 1
    private var paused = false
    private var lost = false
    private var won = false
    private var last = System.currentTimeMillis()
    private var moveDir = -1
    private var firing = false
    private var w = 0f
    private var h = 0f

    override fun onSizeChanged(width: Int, height: Int, oldw: Int, oldh: Int) {
        w = width.toFloat(); h = height.toFloat()
        resetLevel()
    }

    private fun resetLevel() {
        bullets.clear(); enemies.clear(); walls.clear()
        player.x = w * .18f; player.y = h * .52f; player.dir = 1
        val cell = min(w, h) / 12f
        for (i in 0..5) {
            val x = w * (.34f + (i % 3) * .12f)
            val y = h * (.25f + (i / 3) * .42f)
            walls.add(RectF(x, y, x + cell, y + cell))
        }
        repeat(min(2 + level, 6)) { i ->
            enemies.add(Tank(w * .72f + (i % 2) * 60f, h * (.25f + (i / 2) * .22f), 3))
        }
        last = System.currentTimeMillis()
    }

    override fun onDraw(c: Canvas) {
        super.onDraw(c)
        if (w == 0f || h == 0f) return
        c.drawColor(Color.rgb(28, 47, 43))
        p.color = Color.rgb(39, 67, 56); p.style = Paint.Style.FILL
        val tile = 42f
        var yy = 0f
        while (yy < h) { var xx = 0f; while (xx < w) { c.drawRect(xx, yy, xx+tile-2, yy+tile-2, p); xx += tile }; yy += tile }
        for (wall in walls) {
            p.color = Color.rgb(168, 104, 55); c.drawRoundRect(wall, 4f, 4f, p)
            p.color = Color.rgb(215, 155, 91); p.style = Paint.Style.STROKE; p.strokeWidth = 3f
            c.drawLine(wall.left+3, wall.top+wall.height()/2, wall.right-3, wall.top+wall.height()/2, p); p.style = Paint.Style.FILL
        }
        drawTank(c, player, Color.rgb(63, 190, 91), true)
        enemies.forEach { drawTank(c, it, Color.rgb(220, 70, 60), false) }
        bullets.forEach { b -> p.color = if (b.enemy) Color.YELLOW else Color.WHITE; c.drawCircle(b.x, b.y, 5f, p) }
        p.color = Color.WHITE; p.textSize = 24f; p.typeface = android.graphics.Typeface.DEFAULT_BOLD
        c.drawText("HÖJOM TANK", 22f, 32f, p)
        p.textSize = 19f; c.drawText("BALL: $score     HAYOT: ${player.hp}     BOSQICH: $level", 22f, 59f, p)
        drawControls(c)
        if (paused || lost || won) {
            p.color = 0xCC000000.toInt(); c.drawRect(0f,0f,w,h,p)
            p.color = Color.WHITE; p.textAlign = Paint.Align.CENTER; p.textSize = 42f
            c.drawText(if (lost) "O‘YIN TUGADI" else if (won) "G‘ALABA!" else "PAUZA", w/2, h/2, p)
            p.textSize = 20f; c.drawText("Qayta boshlash uchun ekranga bosing", w/2, h/2+42f, p)
            p.textAlign = Paint.Align.LEFT
        }
        if (!paused && !lost && !won) updateGame()
        postInvalidateDelayed(16)
    }

    private fun drawTank(c: Canvas, t: Tank, color: Int, isPlayer: Boolean) {
        c.save(); c.translate(t.x, t.y); c.rotate(t.dir * 90f)
        p.color = Color.DKGRAY; c.drawRoundRect(-19f,-16f,19f,16f,5f,5f,p)
        p.color = color; c.drawRoundRect(-14f,-12f,14f,12f,4f,4f,p)
        p.color = Color.rgb(35,40,35); c.drawCircle(0f,0f,7f,p)
        p.color = Color.LTGRAY; c.drawRect(-3f,-27f,3f,2f,p)
        c.restore()
    }

    private fun drawControls(c: Canvas) {
        val cy = h - 75f
        p.color = 0x668FFFFFF.toInt()
        c.drawCircle(72f, cy, 34f, p); c.drawCircle(152f, cy, 34f, p)
        c.drawCircle(112f, cy-39f, 34f, p); c.drawCircle(112f, cy+39f, 34f, p)
        p.color = Color.WHITE; p.textSize = 24f
        c.drawText("‹", 60f, cy+9f, p); c.drawText("›", 141f, cy+9f, p)
        c.drawText("▲", 96f, cy-30f, p); c.drawText("▼", 96f, cy+49f, p)
        p.color = 0xAAE53935.toInt(); c.drawCircle(w-82f, cy, 48f, p)
        p.color = Color.WHITE; p.textSize = 18f; c.drawText("OTISH", w-111f, cy+6f, p)
    }

    private fun updateGame() {
        val now = System.currentTimeMillis()
        val dt = min(32L, now-last).toFloat()/16f; last = now
        val speed = 3.2f * dt
        when(moveDir) {
            0 -> { player.y -= speed; player.dir = 0 }
            1 -> { player.x += speed; player.dir = 1 }
            2 -> { player.y += speed; player.dir = 2 }
            3 -> { player.x -= speed; player.dir = 3 }
        }
        player.x = player.x.coerceIn(25f,w-25f); player.y = player.y.coerceIn(75f,h-35f)
        if (firing && now-player.cooldown > 350) {
            shoot(player, false); player.cooldown = now
        }
        enemies.forEach { e ->
            if (now-e.cooldown > 900) {
                val d = ((now/1200 + e.x.toLong()/50) % 4).toInt()
                e.dir = d
                if (now % 3L == 0L) { shoot(e, true); e.cooldown = now }
            }
            val step = 1.15f*dt
            when(e.dir) { 0 -> e.y-=step; 1 -> e.x+=step; 2 -> e.y+=step; 3 -> e.x-=step }
            if (e.x < w*.48f || e.x > w-25 || e.y < 80 || e.y > h-35) e.dir = (e.dir+2)%4
        }
        val it = bullets.iterator()
        while(it.hasNext()) {
            val b=it.next(); b.x+=b.vx*dt; b.y+=b.vy*dt
            var hit = b.x<0 || b.x>w || b.y<0 || b.y>h
            if (walls.any { b.x>it.left && b.x<it.right && b.y>it.top && b.y<it.bottom }) hit=true
            if (!b.enemy) {
                val target=enemies.firstOrNull { abs(it.x-b.x)<22 && abs(it.y-b.y)<22 }
                if(target!=null) { enemies.remove(target); score+=10; hit=true }
            } else if (abs(player.x-b.x)<22 && abs(player.y-b.y)<22) {
                player.hp--; hit=true; if(player.hp<=0) lost=true
            }
            if(hit) it.remove()
        }
        if(enemies.isEmpty()) { if(level>=5) won=true else { level++; resetLevel() } }
    }

    private fun shoot(t: Tank, enemy: Boolean) {
        val a=t.dir*PI.toFloat()/2f-PI.toFloat()/2f
        bullets.add(Bullet(t.x+cos(a)*27f,t.y+sin(a)*27f,cos(a)*8f,sin(a)*8f,enemy))
    }

    override fun onTouchEvent(e: MotionEvent): Boolean {
        val x=e.x; val y=e.y; val cy=h-75f
        if(e.action==MotionEvent.ACTION_UP) { moveDir=-1; firing=false; return true }
        if(e.action==MotionEvent.ACTION_DOWN || e.action==MotionEvent.ACTION_MOVE) {
            if(paused || lost || won) { paused=false; lost=false; won=false; score=0; level=1; player.hp=3; resetLevel(); return true }
            if(x>w-145f && abs(y-cy)<70f) { firing=true; return true }
            if(x<210f && y>h-170f) {
                moveDir = when {
                    y<cy-20 -> 0
                    y>cy+20 -> 2
                    x<95 -> 3
                    else -> 1
                }
            } else if(x>w-145f && y<85f) paused=true
        }
        return true
    }
}
