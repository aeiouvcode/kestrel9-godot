class_name K9Enemy
extends Node2D

const PAL_INK: = Color("17140f")
const PAL_AMBER: = Color("e8850c")
const PAL_AMBER2: = Color("ffb03a")
const PAL_RED: = Color("c23a22")

var type: = "grunt"
var cfg: = {}
var hp: = 30.0
var state: = "rising"
var t: = 0.0
var aim_t: = 1.7
var aim_max: = 1.7
var burst_left: = 1
var hit_flash: = 0.0
var muzzle_t: = 0.0
var radio_t: = 0.0
var radio_max: = 3.5
var vx: = 0.0
var fx: = 0.5
var fy: = 0.55
var spin_dir: = 1.0
var head_pos: = Vector2.ZERO
var head_r: = 10.0
var body_pos: = Vector2.ZERO
var body_r: = 20.0
var body_h: = 40.0

func setup(p_type: String, p_cfg: Dictionary, x: float, y: float, diff_aim: float) -> void :
	type = p_type
	cfg = p_cfg
	hp = cfg.hp
	fx = x
	fy = y
	aim_max = cfg.aim * diff_aim * randf_range(0.9, 1.15)
	aim_t = aim_max
	burst_left = cfg.burst
	if type == "oracle": vx = 0.12

func alive() -> bool:
	return state != "dying" and state != "dead"

func tick(dt: float, viewport: Vector2) -> void :
	t += dt
	hit_flash = max(0.0, hit_flash - dt)
	muzzle_t = max(0.0, muzzle_t - dt)
	if type == "rusher" and state == "aiming":
		fx = clamp(fx + sin(t * 2.3) * 0.0009 * dt * 60.0, 0.08, 0.92)
	if type == "oracle" and (state == "aiming" or state == "rising"):
		fx += vx * dt
		if fx > 0.78 or fx < 0.22: vx *= -1
	position = Vector2(fx * viewport.x, fy * viewport.y)
	queue_redraw()

func _draw() -> void :
	var base: float = 42.0 * cfg.scale
	var rise: float
	if state == "rising": rise = min(1.0, t / 0.35)
	elif state == "dying": rise = max(0.0, 1.0 - t / 0.45)
	else: rise = 1.0
	rise = 1.0 - pow(1.0 - rise, 3)
	var body_h_px: float = base * 1.9 * rise

	draw_ellipse_shadow(base, rise)
	var y: float = - body_h_px * 0.5
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if state == "dying":
		modulate.a = max(0.0, 1.0 - t / 0.45)
		draw_set_transform(Vector2(0, y), t * 2.2 * spin_dir, Vector2.ONE)
		draw_set_transform(Vector2(0, y + t * base * 0.8), t * 2.2 * spin_dir, Vector2.ONE)

	draw_circle(Vector2(0, y), base * 0.42, PAL_INK)
	draw_rect(Rect2(Vector2( - base * 0.42, y), Vector2(base * 0.84, body_h_px * 0.5)), PAL_INK)

	var hy: float = y - body_h_px * 0.5 - base * 0.28
	draw_circle(Vector2(0, hy), base * 0.3, PAL_INK)

	draw_rect(Rect2(Vector2( - base * 0.2, hy - base * 0.06), Vector2(base * 0.4, base * 0.09)), PAL_RED if type == "oracle" else PAL_AMBER)

	draw_line(Vector2( - base * 0.1, y - body_h_px * 0.1), Vector2(base * 0.35, y + base * 0.1), PAL_INK, base * 0.14, true)
	draw_line(Vector2(base * 0.2, y + base * 0.05), Vector2(base * 0.6, y + base * 0.12), PAL_INK, base * 0.14, true)
	if type == "heavy" or type == "oracle":
		draw_rect(Rect2(Vector2( - base * 0.34, y - body_h_px * 0.28), Vector2(base * 0.68, body_h_px * 0.34)), Color(0, 0, 0, 0.35))
	if hit_flash > 0:
		draw_circle(Vector2(0, y), base * 0.55, Color(1, 1, 1, hit_flash * 4.0))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	head_pos = position + Vector2(0, hy)
	head_r = base * 0.34
	body_pos = position + Vector2(0, y + body_h_px * 0.2)
	body_r = base * 0.55

	if muzzle_t > 0:
		draw_circle(Vector2(base * 0.6, y + base * 0.12), base * 0.5 * (muzzle_t / 0.09), Color(1, 0.69, 0.23, 0.85 * (muzzle_t / 0.09)))

	if state == "aiming":
		var p: = 1.0 - aim_t / aim_max
		draw_arc(Vector2(0, hy), base * (0.85 - 0.45 * p), 0, TAU * p, 24, PAL_RED if type == "sniper" else PAL_AMBER, 3.0, true)

	if radio_t > 0:
		var blink: bool = sin(Time.get_ticks_msec() / 90.0) > 0
		draw_circle(Vector2(base * 0.5, hy - base * 0.6), base * 0.14, PAL_AMBER2 if blink else PAL_AMBER)
		draw_arc(Vector2(base * 0.5, hy - base * 0.6), base * 0.3, - PI / 2, - PI / 2 + TAU * (radio_t / radio_max), 20, PAL_RED, 2.5, true)

func draw_ellipse_shadow(base: float, rise: float) -> void :
	var pts: = PackedVector2Array()
	for i in 17:
		var a: = TAU * i / 16.0
		pts.append(Vector2(cos(a) * (base * 0.5 * rise + base * 0.2), base * 0.1 + sin(a) * base * 0.12))
	draw_colored_polygon(pts, Color(0.09, 0.08, 0.06, 0.28))
