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
    private var movePointerId = -1
    private var firePointerId = -1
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
        p.color = 0x66888888.toInt()
        c.drawCircle(72f, cy, 42f, p); c.drawCircle(152f, cy, 42f, p)
        c.drawCircle(112f, cy-45f, 42f, p); c.drawCircle(112f, cy+45f, 42f, p)
        p.color = Color.WHITE; p.textSize = 30f
        c.drawText("‹", 58f, cy+11f, p); c.drawText("›", 139f, cy+11f, p)
        c.drawText("▲", 91f, cy-31f, p); c.drawText("▼", 91f, cy+56f, p)
        p.color = 0xAAE53935.toInt(); c.drawCircle(w-86f, cy, 56f, p)
        p.color = Color.WHITE; p.textSize = 21f; c.drawText("OTISH", w-121f, cy+7f, p)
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

    private fun updatePointer(id: Int, x: Float, y: Float) {
        val cy = h - 75f
        if (id == firePointerId) firing = x > w - 155f && abs(y - cy) < 85f
        if (id == movePointerId && x < 235f && y > h - 195f) {
            moveDir = when { y < cy - 24f -> 0; y > cy + 24f -> 2; x < 112f -> 3; else -> 1 }
        }
    }

    private fun releasePointer(id: Int) {
        if (id == movePointerId) { movePointerId = -1; moveDir = -1 }
        if (id == firePointerId) { firePointerId = -1; firing = false }
    }

    override fun onTouchEvent(e: MotionEvent): Boolean {
        val index = e.actionIndex
        val id = e.getPointerId(index)
        val x = e.getX(index)
        val y = e.getY(index)
        val cy = h - 75f
        when (e.actionMasked) {
            MotionEvent.ACTION_DOWN, MotionEvent.ACTION_POINTER_DOWN -> {
                if (paused || lost || won) {
                    paused = false; lost = false; won = false; score = 0; level = 1; player.hp = 3; resetLevel(); return true
                }
                if (x > w - 155f && abs(y - cy) < 85f) { firePointerId = id; firing = true }
                else if (x < 235f && y > h - 195f) { movePointerId = id; updatePointer(id, x, y) }
                else if (x > w - 145f && y < 85f) paused = true
            }
            MotionEvent.ACTION_MOVE -> { for (i in 0 until e.pointerCount) updatePointer(e.getPointerId(i), e.getX(i), e.getY(i)) }
            MotionEvent.ACTION_POINTER_UP, MotionEvent.ACTION_UP, MotionEvent.ACTION_CANCEL -> {
                releasePointer(id)
                if (e.actionMasked == MotionEvent.ACTION_CANCEL) { movePointerId = -1; firePointerId = -1; moveDir = -1; firing = false }
            }
        }
        return true
    }
}
