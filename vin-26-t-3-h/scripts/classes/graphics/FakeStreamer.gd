extends Control
# Faux streamer dessiné en code, affiché à la place de la webcam quand il n'y en a pas

const WALL_COLOR : Color = Color(0.13, 0.09, 0.27, 1)
const LED_COLOR : Color = Color(0.23, 0.77, 0.78, 1)
const NEON_COLOR : Color = Color(0.86, 0, 1, 1)
const CHAIR_COLOR : Color = Color(0.22, 0.15, 0.4, 1)
const HOODIE_COLOR : Color = Color(0.36, 0.17, 0.76, 1)
const SKIN_COLOR : Color = Color(0.93, 0.76, 0.62, 1)
const HAIR_COLOR : Color = Color(0.2, 0.12, 0.1, 1)
const HEADSET_COLOR : Color = Color(0.1, 0.1, 0.12, 1)
const MOUTH_COLOR : Color = Color(0.45, 0.12, 0.15, 1)
const DESK_COLOR : Color = Color(0.1, 0.08, 0.2, 1)
const LIVE_COLOR : Color = Color(0.9, 0.15, 0.2, 1)

const BLINK_EVERY_MIN : float = 2.0
const BLINK_EVERY_MAX : float = 5.0
const BLINK_DURATION : float = 0.12

var talking : bool = true

var m_time : float = 0.0
var m_nextBlink : float = 2.0
var m_blinkUntil : float = 0.0
var m_talkUntil : float = 0.0
var m_pauseUntil : float = 0.0


func _process(delta : float) -> void:
	if not visible:
		return
	m_time += delta
	if m_time >= m_nextBlink:
		m_blinkUntil = m_time + BLINK_DURATION
		m_nextBlink = m_time + randf_range(BLINK_EVERY_MIN, BLINK_EVERY_MAX)
	# Il parle par phrases : quelques secondes de parole, puis une petite pause
	if m_time >= m_talkUntil and m_time >= m_pauseUntil:
		m_talkUntil = m_time + randf_range(1.0, 3.0)
		m_pauseUntil = m_talkUntil + randf_range(0.3, 1.0)
	queue_redraw()


func _draw() -> void:
	var w : float = size.x
	var h : float = size.y
	var s : float = minf(w, h)
	var cx : float = w * 0.5
	var bob : float = sin(m_time * 2.0) * s * 0.006

	# Décor : mur, bande LED, néon et étagère
	draw_rect(Rect2(0, 0, w, h), WALL_COLOR)
	draw_rect(Rect2(0, h * 0.08, w, s * 0.012), LED_COLOR)
	draw_rect(Rect2(w * 0.08, h * 0.2, s * 0.22, s * 0.012), Color(1, 1, 1, 0.15))
	draw_rect(Rect2(w * 0.1, h * 0.2 - s * 0.08, s * 0.04, s * 0.08), LED_COLOR.darkened(0.3))
	draw_rect(Rect2(w * 0.15, h * 0.2 - s * 0.06, s * 0.04, s * 0.06), NEON_COLOR.darkened(0.3))
	draw_arc(Vector2(w * 0.82, h * 0.25), s * 0.07, 0, TAU, 32, NEON_COLOR, s * 0.012, true)

	# Chaise
	var chairRect := Rect2(cx - s * 0.2, h * 0.3, s * 0.4, h * 0.75)
	draw_rect(chairRect, CHAIR_COLOR)
	draw_circle(Vector2(cx, h * 0.3), s * 0.2, CHAIR_COLOR)

	# Corps (sweat)
	var shoulderY : float = h * 0.72 + bob
	draw_colored_polygon(PackedVector2Array([
		Vector2(cx - s * 0.3, h), Vector2(cx - s * 0.24, shoulderY),
		Vector2(cx + s * 0.24, shoulderY), Vector2(cx + s * 0.3, h)]), HOODIE_COLOR)
	draw_circle(Vector2(cx - s * 0.22, shoulderY + s * 0.04), s * 0.06, HOODIE_COLOR)
	draw_circle(Vector2(cx + s * 0.22, shoulderY + s * 0.04), s * 0.06, HOODIE_COLOR)
	draw_line(Vector2(cx - s * 0.05, shoulderY), Vector2(cx - s * 0.06, shoulderY + s * 0.12), LED_COLOR, s * 0.01)
	draw_line(Vector2(cx + s * 0.05, shoulderY), Vector2(cx + s * 0.06, shoulderY + s * 0.12), LED_COLOR, s * 0.01)

	# Cou et tête
	var r : float = s * 0.14
	var head := Vector2(cx, h * 0.5 + bob)
	draw_rect(Rect2(cx - s * 0.04, head.y + r * 0.6, s * 0.08, shoulderY - head.y - r * 0.5), SKIN_COLOR.darkened(0.1))
	draw_circle(head - Vector2(0, r * 0.12), r * 1.06, HAIR_COLOR)
	draw_circle(head + Vector2(0, r * 0.08), r * 0.94, SKIN_COLOR)
	draw_colored_polygon(PackedVector2Array([
		head + Vector2(-r * 0.95, -r * 0.2), head + Vector2(-r * 0.6, -r * 0.75),
		head + Vector2(r * 0.4, -r * 0.8), head + Vector2(r * 0.95, -r * 0.25),
		head + Vector2(r * 0.2, -r * 0.45)]), HAIR_COLOR)

	# Yeux (clignent) et joues
	var eyeY : float = head.y + r * 0.05
	for side : float in [-1.0, 1.0]:
		var eye := Vector2(cx + side * r * 0.38, eyeY)
		if m_time < m_blinkUntil:
			draw_line(eye - Vector2(r * 0.1, 0), eye + Vector2(r * 0.1, 0), HAIR_COLOR, s * 0.008)
		else:
			draw_circle(eye, r * 0.09, HAIR_COLOR)
			draw_circle(eye + Vector2(r * 0.03, -r * 0.03), r * 0.03, Color.WHITE)
		draw_circle(Vector2(cx + side * r * 0.55, eyeY + r * 0.28), r * 0.1, Color(1, 0.5, 0.5, 0.35))

	# Bouche : s'ouvre et se ferme quand il parle
	var mouth := Vector2(cx, head.y + r * 0.5)
	if talking and m_time < m_talkUntil:
		var open : float = (sin(m_time * 18.0) * 0.5 + 0.5) * r * 0.16 + r * 0.03
		draw_set_transform(mouth, 0, Vector2(1.0, open / (r * 0.14)))
		draw_circle(Vector2.ZERO, r * 0.14, MOUTH_COLOR)
		draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	else:
		draw_arc(mouth - Vector2(0, r * 0.1), r * 0.18, 0.3, PI - 0.3, 16, MOUTH_COLOR, s * 0.008, true)

	# Casque
	draw_arc(head, r * 1.12, PI * 1.05, PI * 1.95, 32, HEADSET_COLOR, s * 0.02, true)
	draw_circle(head + Vector2(-r * 1.05, r * 0.05), r * 0.24, HEADSET_COLOR)
	draw_circle(head + Vector2(r * 1.05, r * 0.05), r * 0.24, HEADSET_COLOR)
	draw_circle(head + Vector2(-r * 1.05, r * 0.05), r * 0.12, LED_COLOR)
	draw_circle(head + Vector2(r * 1.05, r * 0.05), r * 0.12, LED_COLOR)

	# Micro sur bras articulé
	var micBase := Vector2(w * 0.85, h)
	var micElbow := Vector2(w * 0.78, h * 0.62)
	var micHead := Vector2(cx + r * 0.9, head.y + r * 0.75)
	draw_line(micBase, micElbow, HEADSET_COLOR, s * 0.014)
	draw_line(micElbow, micHead, HEADSET_COLOR, s * 0.014)
	draw_set_transform(micHead, -0.5, Vector2.ONE)
	draw_rect(Rect2(-r * 0.18, -r * 0.32, r * 0.36, r * 0.64), Color(0.25, 0.25, 0.3))
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)

	# Bureau et clavier lumineux
	draw_rect(Rect2(0, h * 0.9, w, h * 0.1), DESK_COLOR)
	draw_rect(Rect2(cx - s * 0.25, h * 0.92, s * 0.5, h * 0.04), LED_COLOR.darkened(0.4))

	# Pastille LIVE qui clignote
	var liveRect := Rect2(s * 0.04, h * 0.08 + s * 0.04, s * 0.16, s * 0.07)
	draw_rect(liveRect, Color(0, 0, 0, 0.5))
	if fmod(m_time, 1.2) < 0.8:
		draw_circle(liveRect.position + Vector2(s * 0.035, liveRect.size.y * 0.5), s * 0.015, LIVE_COLOR)
	var font : Font = get_theme_default_font()
	var fontSize : int = int(s * 0.045)
	draw_string(font, liveRect.position + Vector2(s * 0.06, liveRect.size.y * 0.5 + fontSize * 0.35), "LIVE", HORIZONTAL_ALIGNMENT_LEFT, -1, fontSize, Color.WHITE)
