extends Node2D


const K9Data = preload("res://scripts/data.gd")
const K9Audio = preload("res://scripts/audio.gd")
const K9Enemy = preload("res://scripts/enemy.gd")
const K9FG = preload("res://scripts/fg.gd")
const PAL: = {
	"paper": Color("e8e0cd"), "sky_a": Color("efe8d6"), "sky_b": Color("d9cdaf"), 
	"far": Color("b3a684"), "mid": Color("7c6f52"), "near": Color("3a3223"), 
	"ink": Color("17140f"), "amber": Color("e8850c"), "amber2": Color("ffb03a"), "red": Color("c23a22"), 
}

var audio: K9Audio
var screen: = "menu"
var mode: = "campaign"
var mission: = {}
var m_idx: = 0
var stop_idx: = 0
var stop: = {}
var enemies: Array[K9Enemy] = []
var spawn_queue: = []
var stop_t: = 0.0
var hp: = 100.0
var cover: = false
var scoped: = false
var wpn: = {}
var wpn_id: = "p9"
var ammo: = 0
var firing: = false
var fire_t: = 0.0
var bloom: = 0.0
var reloading: = false
var reload_t: = 0.0
var kills: = 0
var headshots: = 0
var shots: = 0
var hits: = 0
var t0: = 0
var stealth_star: = true
var alarmed: = false
var dead_star: = true
var over: = false
var paused: = false
var holdout: = false
var wave: = 0
var shake: = 0.0
var hitstop: = 0.0
var slowmo: = 0.0
var chain: = 0
var last_head_t: = 0
var steady_t: = 0.0
var gun_kick: = 0.0
var muzzle_t: = 0.0
var sway_t: = 0.0
var aim: = Vector2.ZERO
var parts: = []
var defuse: = {}
var elapsed: = 0.0

var SAVE: = {"credits": 0, "missions": {}, "weapons": ["p9"], "primary": "p9", "sound": true, "diff": "regular", "elite": false, "holdout_best": 0, "seen_how": false}


var ui: CanvasLayer
var hud: Control
var screens: = {}
var hp_fill: ColorRect
var hud_mission: Label
var hud_kills: Label
var ammo_label: Label
var toast_label: Label
var toast_t: = 0.0
var score_pops: = []

func _ready() -> void :
	randomize()
	audio = K9Audio.new()
	add_child(audio)
	audio.build_sounds()
	fg = K9FG.new()
	fg.game = self
	fg.z_index = 10
	add_child(fg)
	load_save()
	audio.enabled = SAVE.sound
	build_ui()
	show_screen("menu")
	set_process(true)

func vp() -> Vector2:
	return get_viewport_rect().size


func load_save() -> void :
	var cf: = ConfigFile.new()
	if cf.load("user://kestrel9.cfg") != OK: return
	SAVE.credits = cf.get_value("s", "credits", 0)
	SAVE.missions = cf.get_value("s", "missions", {})
	SAVE.weapons = cf.get_value("s", "weapons", ["p9"])
	SAVE.primary = cf.get_value("s", "primary", "p9")
	SAVE.sound = cf.get_value("s", "sound", true)
	SAVE.diff = cf.get_value("s", "diff", "regular")
	SAVE.elite = cf.get_value("s", "elite", false)
	SAVE.holdout_best = cf.get_value("s", "holdout_best", 0)
	SAVE.seen_how = cf.get_value("s", "seen_how", false)

func persist() -> void :
	var cf: = ConfigFile.new()
	for k in SAVE.keys(): cf.set_value("s", k, SAVE[k])
	cf.save("user://kestrel9.cfg")

func diff_mul() -> Dictionary:
	return {"aim": 0.68, "dmg": 1.35} if SAVE.diff == "elite" else {"aim": 1.0, "dmg": 1.0}


func mk_button(text: String) -> Button:
	var b: = Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, 52)
	var sb: = StyleBoxFlat.new()
	sb.bg_color = PAL.ink
	sb.content_margin_left = 16;sb.content_margin_right = 16
	sb.content_margin_top = 12;sb.content_margin_bottom = 12
	b.add_theme_stylebox_override("normal", sb)
	var sb2: = StyleBoxFlat.new()
	sb2.bg_color = PAL.amber
	b.add_theme_stylebox_override("pressed", sb2)
	b.add_theme_stylebox_override("hover", sb2)
	b.add_theme_color_override("font_color", PAL.paper)
	b.add_theme_color_override("font_pressed_color", PAL.ink)
	b.add_theme_color_override("font_hover_color", PAL.ink)
	return b

func mk_panel() -> PanelContainer:
	var p: = PanelContainer.new()
	var sb: = StyleBoxFlat.new()
	sb.bg_color = Color("f2ebd8")
	sb.border_color = PAL.ink
	sb.set_border_width_all(3)
	sb.content_margin_left = 18;sb.content_margin_right = 18
	sb.content_margin_top = 14;sb.content_margin_bottom = 14
	p.add_theme_stylebox_override("panel", sb)
	return p

func mk_label(text: String, size: = 15, col: = Color("17140f")) -> Label:
	var l: = Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l

func screen_base() -> Control:
	var c: = CenterContainer.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg: = ColorRect.new()
	bg.color = Color("e4dac1")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.add_child(bg)
	c.move_child(bg, 0)
	var frame: = mk_panel()
	frame.custom_minimum_size = Vector2(min(360, 0), 0)
	var vb: = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	frame.add_child(vb)
	c.add_child(frame)
	c.set_meta("vb", vb)
	return c

func build_ui() -> void :
	ui = CanvasLayer.new()
	add_child(ui)

	var menu: = screen_base()
	var vb: VBoxContainer = menu.get_meta("vb")
	var stamp: = mk_label("CLASSIFIED // TIER-1", 13, PAL.red)
	vb.add_child(stamp)
	var title: = mk_label("KESTREL-9", 34, PAL.ink)
	vb.add_child(title)
	vb.add_child(mk_label("TACTICAL ON-RAILS - FIELD PROGRAM", 12, Color("5a4f38")))
	var b_campaign: = mk_button("CAMPAIGN")
	b_campaign.pressed.connect( func(): build_campaign();show_screen("campaign"))
	vb.add_child(b_campaign)
	var b_holdout: = mk_button("HOLDOUT - ENDLESS")
	b_holdout.pressed.connect(start_holdout)
	vb.add_child(b_holdout)
	var b_arm: = mk_button("ARMORY")
	b_arm.pressed.connect( func(): build_armory();show_screen("armory"))
	vb.add_child(b_arm)
	var b_opt: = mk_button("OPTIONS")
	b_opt.pressed.connect( func(): refresh_settings();show_screen("settings"))
	vb.add_child(b_opt)
	vb.add_child(mk_label("Drag to aim · FIRE · COVER", 11, Color("6b5f45")))
	screens["menu"] = menu
	ui.add_child(menu)

	var camp: = screen_base()
	vb = camp.get_meta("vb")
	vb.add_child(mk_label("OPERATION DOSSIER", 14, PAL.red))
	var clist: = VBoxContainer.new()
	clist.add_theme_constant_override("separation", 6)
	vb.add_child(clist)
	camp.set_meta("list", clist)
	var b_back: = mk_button("BACK")
	b_back.pressed.connect( func(): show_screen("menu"))
	vb.add_child(b_back)
	screens["campaign"] = camp
	ui.add_child(camp)

	var brief: = screen_base()
	vb = brief.get_meta("vb")
	var bt: = mk_label("", 22, PAL.ink);brief.set_meta("title", bt)
	var bb: = mk_label("", 13, Color("3a3223"));brief.set_meta("body", bb)
	var bo: = mk_label("", 12, PAL.red);brief.set_meta("obj", bo)
	vb.add_child(bt);vb.add_child(bb);vb.add_child(bo)
	var b_dep: = mk_button("DEPLOY")
	brief.set_meta("deploy", b_dep)
	vb.add_child(b_dep)
	var b_bb: = mk_button("BACK")
	b_bb.pressed.connect( func(): build_campaign();show_screen("campaign"))
	vb.add_child(b_bb)
	screens["brief"] = brief
	ui.add_child(brief)

	var arm: = screen_base()
	vb = arm.get_meta("vb")
	var acr: = mk_label("", 15, PAL.ink);arm.set_meta("credits", acr)
	vb.add_child(acr)
	var agrid: = VBoxContainer.new()
	agrid.add_theme_constant_override("separation", 6)
	vb.add_child(agrid)
	arm.set_meta("list", agrid)
	var b_ab: = mk_button("BACK")
	b_ab.pressed.connect( func(): show_screen("menu"))
	vb.add_child(b_ab)
	screens["armory"] = arm
	ui.add_child(arm)

	var st: = screen_base()
	vb = st.get_meta("vb")
	var b_snd: = mk_button("SOUND: ON");st.set_meta("sound", b_snd)
	b_snd.pressed.connect( func():
		SAVE.sound = not SAVE.sound
		audio.enabled = SAVE.sound
		persist();refresh_settings())
	vb.add_child(b_snd)
	var b_dif: = mk_button("DIFFICULTY: REGULAR");st.set_meta("diff", b_dif)
	b_dif.pressed.connect( func():
		if SAVE.elite:
			SAVE.diff = "elite" if SAVE.diff == "regular" else "regular"
			persist();refresh_settings()
		else:
			toast("FINISH CAMPAIGN TO UNLOCK ELITE"))
	vb.add_child(b_dif)
	var b_wipe: = mk_button("WIPE PROGRESS")
	b_wipe.pressed.connect( func():
		SAVE = {"credits": 0, "missions": {}, "weapons": ["p9"], "primary": "p9", "sound": true, "diff": "regular", "elite": false, "holdout_best": 0, "seen_how": false}
		persist();refresh_settings();toast("PROGRESS WIPED"))
	vb.add_child(b_wipe)
	var b_sb: = mk_button("BACK")
	b_sb.pressed.connect( func(): show_screen("menu"))
	vb.add_child(b_sb)
	screens["settings"] = st
	ui.add_child(st)

	var deb: = screen_base()
	vb = deb.get_meta("vb")
	var ds: = mk_label("", 14, PAL.red);deb.set_meta("stamp", ds)
	var dt2: = mk_label("", 22, PAL.ink);deb.set_meta("title", dt2)
	var dst: = mk_label("", 32, PAL.amber);deb.set_meta("stars", dst)
	var dr: = mk_label("", 14, PAL.ink);deb.set_meta("rows", dr)
	var de: = mk_label("", 13, Color("3a3223"));deb.set_meta("ending", de)
	vb.add_child(ds);vb.add_child(dt2);vb.add_child(dst);vb.add_child(dr);vb.add_child(de)
	var b_next: = mk_button("CONTINUE")
	b_next.pressed.connect( func():
		if mode == "campaign": build_campaign();show_screen("campaign")
		else: show_screen("menu"))
	vb.add_child(b_next)
	screens["debrief"] = deb
	ui.add_child(deb)

	var pz: = screen_base()
	vb = pz.get_meta("vb")
	vb.add_child(mk_label("PAUSED", 22, PAL.red))
	var b_res: = mk_button("RESUME")
	b_res.pressed.connect( func(): paused = false;show_screen("play");audio.ambient(true))
	vb.add_child(b_res)
	var b_rst: = mk_button("RESTART MISSION")
	b_rst.pressed.connect( func():
		paused = false
		if holdout: start_holdout()
		else: start_mission(m_idx))
	vb.add_child(b_rst)
	var b_abt: = mk_button("ABORT TO MENU")
	b_abt.pressed.connect( func(): paused = false;over = true;audio.ambient(false);show_screen("menu"))
	vb.add_child(b_abt)
	screens["pause"] = pz
	ui.add_child(pz)

	hud = Control.new()
	hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(hud)
	var hp_bg: = ColorRect.new()
	hp_bg.color = Color(0, 0, 0, 0.6)
	hp_bg.position = Vector2(12, 12)
	hp_bg.size = Vector2(160, 12)
	hud.add_child(hp_bg)
	hp_fill = ColorRect.new()
	hp_fill.color = PAL.amber
	hp_fill.position = Vector2(12, 12)
	hp_fill.size = Vector2(160, 12)
	hud.add_child(hp_fill)
	hud_mission = mk_label("", 12, Color("efe7d3"))
	hud_mission.position = Vector2(190, 8)
	hud_mission.size = Vector2(195, 20)
	hud_mission.autowrap_mode = TextServer.AUTOWRAP_OFF
	hud_mission.clip_text = true
	hud.add_child(hud_mission)
	hud_kills = mk_label("", 15, PAL.amber2)
	hud_kills.position = Vector2(190, 26)
	hud_kills.size = Vector2(195, 22)
	hud_kills.autowrap_mode = TextServer.AUTOWRAP_OFF
	hud_kills.clip_text = true
	hud.add_child(hud_kills)
	ammo_label = mk_label("", 18, PAL.paper)
	ammo_label.position = Vector2(150, 580)
	ammo_label.size = Vector2(140, 60)
	ammo_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	ammo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hud.add_child(ammo_label)
	toast_label = mk_label("", 14, PAL.paper)
	toast_label.add_theme_color_override("font_color", PAL.paper)
	toast_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0))
	toast_label.position = Vector2(20, 130)
	toast_label.size = Vector2(350, 24)
	toast_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_label.visible = false
	hud.add_child(toast_label)

	hud.visible = false

func show_screen(name: String) -> void :
	for k in screens.keys():
		screens[k].visible = (k == name)
	screen = name if name else "play"
	hud.visible = (name == "")
	if name != "": audio.ambient(false)

func toast(msg: String, dur: = 2.0) -> void :
	toast_label.text = msg
	toast_label.visible = true
	toast_t = dur

func refresh_settings() -> void :
	screens.settings.get_meta("sound").text = "SOUND: " + ("ON" if SAVE.sound else "OFF")
	screens.settings.get_meta("diff").text = "DIFFICULTY: " + SAVE.diff.to_upper() + ("" if SAVE.elite else " (LOCKED)")

func build_campaign() -> void :
	var list: VBoxContainer = screens.campaign.get_meta("list")
	for c in list.get_children(): c.queue_free()
	for i in K9Data.MISSIONS.size():
		var m: Dictionary = K9Data.MISSIONS[i]
		var unlocked: bool = i == 0 or SAVE.missions.has(K9Data.MISSIONS[i - 1].id)
		var rec: Dictionary = SAVE.missions.get(m.id, {})
		var b: = mk_button("%d  %s   %s" % [i + 1, m.title, ("★".repeat(rec.get("stars", 0)) + "☆".repeat(3 - rec.get("stars", 0))) if unlocked else "LOCKED"])
		b.disabled = not unlocked
		if unlocked:
			var idx: = i
			b.pressed.connect( func(): open_brief(idx))
		list.add_child(b)

func open_brief(i: int) -> void :
	var m: Dictionary = K9Data.MISSIONS[i]
	screens.brief.get_meta("title").text = "%d. %s - %s" % [i + 1, m.title, m.loc]
	screens.brief.get_meta("body").text = m.brief
	screens.brief.get_meta("obj").text = "\n".join(m.obj.map( func(o): return "▸ " + o))
	var dep: Button = screens.brief.get_meta("deploy")
	for sig in dep.pressed.get_connections(): dep.pressed.disconnect(sig.callable)
	dep.pressed.connect( func(): start_mission(i))
	show_screen("brief")

func build_armory() -> void :
	screens.armory.get_meta("credits").text = "CREDITS: %d" % SAVE.credits
	var list: VBoxContainer = screens.armory.get_meta("list")
	for c in list.get_children(): c.queue_free()
	for id in K9Data.WEAPONS.keys():
		var w: Dictionary = K9Data.WEAPONS[id]
		var owned: bool = id in SAVE.weapons
		var sel: bool = SAVE.primary == id
		var label: String = w.name + ("  [IN USE]" if sel else ("" if owned else "  - %d CR" % w.cost))
		var b: = mk_button(label)
		b.disabled = ( not owned and SAVE.credits < w.cost) or sel
		var wid: String = id
		b.pressed.connect( func():
			if wid in SAVE.weapons:
				SAVE.primary = wid
			elif SAVE.credits >= w.cost:
				SAVE.credits -= w.cost
				SAVE.weapons.append(wid)
				SAVE.primary = wid
				audio.play("good")
			persist();build_armory())
		list.add_child(b)


func start_mission(idx: int) -> void :
	mission = K9Data.MISSIONS[idx]
	m_idx = idx
	mode = "campaign"
	stop_idx = 0
	hp = 100.0
	kills = 0;headshots = 0;shots = 0;hits = 0
	stealth_star = true;alarmed = false;dead_star = true
	over = false;paused = false;holdout = false;wave = 0;elapsed = 0.0
	t0 = Time.get_ticks_msec()
	scoped = mission.type == "sniper"
	equip("lr50" if scoped else SAVE.primary)
	load_stop(0)
	show_screen("")
	audio.ambient(true)
	toast(mission.title + " - " + str(mission.loc), 2.2)
	if idx == 0 and not SAVE.seen_how:
		SAVE.seen_how = true
		persist()
		var tw: = create_tween()
		tw.tween_callback( func(): toast("DRAG anywhere to AIM")).set_delay(2.6)
		tw.tween_callback( func(): toast("Controlled taps stay tight")).set_delay(2.4)
		tw.tween_callback( func(): toast("Aim for the HEAD")).set_delay(2.4)
		tw.tween_callback( func(): toast("COVER to duck - pop out STEADY")).set_delay(2.6)

func start_holdout() -> void :
	mode = "holdout";holdout = true
	mission = {"title": "HOLDOUT", "loc": "KILLHOUSE 7", "act": 1}
	hp = 100.0;kills = 0;headshots = 0;shots = 0;hits = 0
	alarmed = true;dead_star = true;over = false;paused = false;wave = 0;elapsed = 0.0
	t0 = Time.get_ticks_msec()
	scoped = false
	equip(SAVE.primary)
	show_screen("")
	audio.ambient(true)
	next_wave()

func equip(id: String) -> void :
	wpn_id = id
	wpn = K9Data.WEAPONS.get(id, K9Data.WEAPONS.p9)
	ammo = wpn.mag
	reloading = false
	bloom = 0.0
	update_ammo()

func update_ammo() -> void :
	ammo_label.text = "%s\n%d/%d" % [wpn.name, ammo, wpn.mag]
	ammo_label.add_theme_color_override("font_color", PAL.red if ammo <= wpn.mag * 0.25 else PAL.paper)

func update_hp() -> void :
	hp_fill.size.x = 160.0 * clamp(hp, 0.0, 100.0) / 100.0
	hp_fill.color = PAL.red if hp < 30 else PAL.amber

func load_stop(i: int) -> void :
	stop_idx = i
	stop = mission.stops[i]
	for e in enemies: e.queue_free()
	enemies.clear()
	defuse = {}
	spawn_queue = []
	for s in stop.spawns: spawn_queue.append({"t": s[0], "type": s[1], "x": s[2], "y": s[3]})
	stop_t = 0.0
	hud_mission.text = "%s · %d/%d" % [mission.title, i + 1, mission.stops.size()]
	if stop.has("defuse"):
		start_defuse(stop.defuse)
	elif stop.get("stealth", false):
		toast("OVERWATCH - radios blink amber", 2.4)
	update_hp();update_ammo()
	hud_kills.text = "%d DOWN" % kills

func next_stop() -> void :
	if stop_idx + 1 >= mission.stops.size():
		mission_complete()
		return
	var tw: = create_tween()
	tw.tween_callback( func(): load_stop(stop_idx + 1)).set_delay(0.5)

func next_wave() -> void :
	wave += 1
	var n: = 2 + int(ceil(wave * 0.9))
	var types: = ["grunt"]
	if wave >= 2: types.append("rusher")
	if wave >= 3: types.append("sniper")
	if wave >= 4: types.append("heavy")
	var spawns: = []
	for i in n:
		spawns.append([0.5 + i * randf_range(0.5, 1.0), types[randi() % types.size()], randf_range(0.15, 0.85), randf_range(0.45, 0.62)])
	stop = {"bg": K9Data.HOLDOUT_BGS[(wave - 1) % K9Data.HOLDOUT_BGS.size()], "spawns": spawns}
	for e in enemies: e.queue_free()
	enemies.clear()
	defuse = {}
	spawn_queue = []
	for s in spawns: spawn_queue.append({"t": s[0], "type": s[1], "x": s[2], "y": s[3]})
	stop_t = 0.0
	hp = min(100.0, hp + 22.0)
	update_hp()
	toast("WAVE %d" % wave, 1.4)
	hud_mission.text = "HOLDOUT"
	hud_kills.text = "WAVE %d" % wave


func start_defuse(cfg: Dictionary) -> void :
	defuse = {"wires": cfg.wires, "rounds": cfg.rounds, "round": 0, "seq": [], "show_idx": 0, "phase": "show", "cuts": [], "timer": float(cfg.time), "max_time": float(cfg.time), "show_t": 0.0}
	next_defuse_round()
	toast("DEVICE LIVE - cut in order", 2.2)
	audio.play("beep")

func next_defuse_round() -> void :
	defuse.round += 1
	if defuse.round > defuse.rounds:
		defuse = {}
		toast("CHARGE SAFE", 1.8)
		audio.play("win")
		var tw: = create_tween()
		tw.tween_callback(next_stop).set_delay(0.9)
		return
	defuse.seq = []
	for i in defuse.round + 2: defuse.seq.append(randi() % defuse.wires)
	defuse.cuts = []
	defuse.phase = "show"
	defuse.show_idx = 0
	defuse.show_t = 0.0

func defuse_layout() -> Dictionary:
	var v: = vp()
	var bw: float = min(v.x * 0.86, 420.0)
	var n: int = max(1, defuse.get("wires", 5) - 1)
	return {"x0": v.x / 2 - bw / 2 + bw * 0.12, "dw": bw * 0.76 / n, "y0": v.y * 0.32, "y1": v.y * 0.66, 
		"bx": v.x / 2 - bw / 2, "by": v.y * 0.2, "bw": bw, "bh": v.y * 0.56}

func defuse_tap(pos: Vector2) -> void :
	if defuse.is_empty() or defuse.phase != "input": return
	var lay: = defuse_layout()
	for i in defuse.wires:
		var wx: float = lay.x0 + i * lay.dw
		if abs(pos.x - wx) < lay.dw * 0.42 and pos.y > lay.y0 and pos.y < lay.y1:
			if i in defuse.cuts: return
			defuse.cuts.append(i)
			if i == defuse.seq[defuse.cuts.size() - 1]:
				audio.play("good")
				if defuse.cuts.size() == defuse.seq.size(): next_defuse_round()
			else:
				audio.play("bad")
				shake = 0.5
				damage_player(20, true)
				defuse.timer = max(2.0, defuse.timer - 3.0)
				defuse.cuts.pop_back()
			return


func spawn_enemy(q: Dictionary) -> void :
	var e: = K9Enemy.new()
	var dm: = diff_mul()
	e.setup(q.type, K9Data.ETYPES[q.type], q.x, q.y, dm.aim)
	add_child(e)
	enemies.append(e)

func damage_player(dmg: float, ignore_cover: = false) -> void :
	if over: return
	if cover and not ignore_cover: return
	hp -= dmg
	dead_star = false
	shake = min(1.0, shake + 0.35)
	audio.play("hurt")
	update_hp()
	if hp <= 0:
		hp = 0
		if holdout: holdout_end()
		else: mission_fail("OPERATIVE DOWN")

func fire() -> void :
	if over or paused or not defuse.is_empty(): return
	if cover or reloading: return
	var now: = Time.get_ticks_msec()
	if now - fire_t < 60000.0 / wpn.rpm: return
	if ammo <= 0:
		audio.play("dry")
		start_reload()
		return
	fire_t = now
	ammo -= 1
	shots += 1
	bloom = min(1.0, bloom + (0.16 if wpn.auto else 0.28))
	gun_kick = 1.0
	muzzle_t = 0.06
	shake = min(1.0, shake + 0.08)
	audio.play(wpn.kind)
	spawn_shell()
	var steady_mul: = 0.35 if steady_t > 0 else 1.0
	var spread: float = wpn.spread * (1.0 + bloom * 2.2) * (0.45 if scoped else 1.0) * steady_mul
	for p in wpn.pellets:
		var sp: = aim + Vector2(randf_range( - spread, spread), randf_range( - spread, spread))
		spawn_tracer(Vector2(vp().x * 0.62, vp().y * 0.86), sp, false)
		resolve_shot(sp)
	update_ammo()
	if ammo == 0: start_reload()

func resolve_shot(sp: Vector2) -> void :
	var best: K9Enemy = null
	var best_d: = 1000000000.0
	var head: = false
	for e in enemies:
		if not e.alive(): continue
		var hd: = sp.distance_to(e.head_pos)
		if hd < e.head_r * 1.15 and hd < best_d:
			best = e;best_d = hd;head = true
	if best == null:
		best_d = 1000000000.0
		for e in enemies:
			if not e.alive(): continue
			var bd: = sp.distance_to(e.body_pos)
			if bd < e.body_r * 1.35 and bd < best_d:
				best = e;best_d = bd;head = false
	if best == null: return
	hits += 1
	var dmg: float = wpn.dmg
	if head:
		dmg = 999 if best.type in ["grunt", "rusher", "sniper"] else dmg * 2.2
	else:
		dmg *= best.cfg.armor
	best.hp -= dmg
	best.hit_flash = 0.12
	if best.state == "aiming": best.aim_t = min(best.aim_max, best.aim_t + 0.4)
	audio.play("headshot" if head else "hit")
	ink_splat(best.head_pos if head else best.body_pos, head)
	if best.hp <= 0: kill_enemy(best, head)

func kill_enemy(e: K9Enemy, head: bool) -> void :
	e.state = "dying"
	e.t = 0.0
	kills += 1
	var cr: int = e.cfg.cr + (5 if head else 0)
	if head:
		headshots += 1
		hitstop = 0.07
		var now_t: = Time.get_ticks_msec()
		chain = chain + 1 if now_t - last_head_t < 4000 else 1
		last_head_t = now_t
		if chain > 1:
			cr += 5 * (chain - 1)
			score_pop(e.head_pos + Vector2(0, -26), "CHAIN x%d" % chain, true)
	else:
		chain = 0
	SAVE.credits += cr
	score_pop(e.head_pos, ("HEADSHOT +" if head else "+") + str(cr), head)
	if stop.get("stealth", false) and not alarmed:
		var living: = enemies.filter( func(x): return x.alive() and x.radio_t <= 0)
		if living.size() > 0:
			var r: K9Enemy = living[randi() % living.size()]
			r.radio_t = r.radio_max
			audio.play("radio")
	hud_kills.text = "%d DOWN" % kills

func trigger_alarm() -> void :
	if alarmed: return
	alarmed = true
	stealth_star = false
	toast("COMPROMISED - weapons free", 1.8)
	audio.play("bad")
	for e in enemies:
		if e.alive(): e.state = "aiming";e.radio_t = 0.0

func start_reload() -> void :
	if reloading or ammo == wpn.mag: return
	reloading = true
	reload_t = wpn.reload
	audio.play("reload")

func ink_splat(pos: Vector2, big: bool) -> void :
	for i in (9 if big else 5):
		parts.append({"kind": "ink", "pos": pos, "vel": Vector2(randf_range(-160, 160), randf_range(-220, 40)), "r": randf_range(2, 7 if big else 4), "t": 0.0, "life": randf_range(0.3, 0.6)})

func spawn_shell() -> void :
	parts.append({"kind": "shell", "pos": Vector2(vp().x * 0.66, vp().y * 0.8), "vel": Vector2(randf_range(60, 140), randf_range(-160, -80)), "r": 2.5, "t": 0.0, "life": 0.7})

func spawn_tracer(a: Vector2, b: Vector2, enemy: bool) -> void :
	parts.append({"kind": "tracer", "pos": a, "pos2": b, "t": 0.0, "life": 0.08, "enemy": enemy})

func score_pop(pos: Vector2, text: String, red: bool) -> void :
	score_pops.append({"pos": pos, "text": text, "t": 0.0, "red": red})


func _process(dt: float) -> void :
	if paused or screen != "play":
		return
	if hitstop > 0:
		hitstop -= dt
		queue_redraw()
		return
	if slowmo > 0:
		slowmo -= dt
		dt *= 0.35
	elapsed += dt
	gun_kick = max(0.0, gun_kick - dt * 7)
	muzzle_t = max(0.0, muzzle_t - dt)
	bloom = max(0.0, bloom - dt * 0.9)
	steady_t = max(0.0, steady_t - dt)
	shake = max(0.0, shake - dt * 2.4)
	if reloading:
		reload_t -= dt
		if reload_t <= 0:
			reloading = false
			ammo = wpn.mag
			update_ammo()
			audio.play("beep")
	if hp > 0 and hp < 100:
		hp = min(100.0, hp + dt * (9.0 if cover else 3.5))
		update_hp()
	if toast_t > 0:
		toast_t -= dt
		if toast_t <= 0: toast_label.visible = false
	if not defuse.is_empty():
		defuse.timer -= dt
		if defuse.timer <= 0:
			defuse = {}
			audio.play("boom")
			mission_fail("THE CHARGE DETONATED")
			return
		if defuse.phase == "show":
			defuse.show_t += dt
			if defuse.show_t >= 0.7:
				defuse.show_t = 0.0
				defuse.show_idx += 1
				audio.play("beep")
				if defuse.show_idx >= defuse.seq.size(): defuse.phase = "input"
		queue_redraw()
		return
	stop_t += dt
	for i in range(spawn_queue.size() - 1, -1, -1):
		if stop_t >= spawn_queue[i].t:
			spawn_enemy(spawn_queue[i])
			spawn_queue.remove_at(i)
	var dm: = diff_mul()
	var any_alive: = false
	for e in enemies:
		if e.state == "dead": continue
		any_alive = true
		e.tick(dt, vp())
		if e.radio_t > 0:
			e.radio_t -= dt
			if e.radio_t <= 0: trigger_alarm()
		if e.state == "rising" and e.t >= 0.35:
			e.state = "idle" if (stop.get("stealth", false) and not alarmed) else "aiming"
		if e.state == "aiming":
			e.aim_t -= dt * (0.55 if cover else 1.0)
			if e.aim_t <= 0:
				e.burst_left -= 1
				e.muzzle_t = 0.09
				audio.play("enemy")
				spawn_tracer(e.head_pos, Vector2(vp().x / 2 + randf_range(-60, 60), vp().y * 0.9), true)
				if not cover: damage_player(e.cfg.dmg * dm.dmg)
				if e.burst_left <= 0:
					e.burst_left = e.cfg.burst
					e.aim_t = e.aim_max * randf_range(0.85, 1.2)
				else:
					e.aim_t = 0.18
		if e.state == "dying" and e.t >= 0.5:
			e.state = "dead"
			e.visible = false
	if firing and wpn.get("auto", false): fire()
	if not any_alive and spawn_queue.is_empty() and not over:
		if kills > 0: slowmo = 0.55
		if holdout: next_wave()
		else: next_stop()

	for i in range(parts.size() - 1, -1, -1):
		var p = parts[i]
		p.t += dt
		if p.t >= p.life: parts.remove_at(i)
		elif p.kind != "tracer":
			p.pos += p.vel * dt
			p.vel.y += 500 * dt
	for i in range(score_pops.size() - 1, -1, -1):
		score_pops[i].t += dt
		score_pops[i].pos.y -= 40 * dt
		if score_pops[i].t > 0.75: score_pops.remove_at(i)
	queue_redraw()
	if fg: fg.queue_redraw()


const BTN_FIRE: = "fire"
const BTN_COVER: = "cover"
const BTN_RELOAD: = "reload"
const BTN_PAUSE: = "pause"

func btn_rects() -> Dictionary:
	var v: = vp()
	return {
		"fire": Rect2(v.x - 118, v.y - 124, 96, 96), 
		"cover": Rect2(20, v.y - 108, 76, 76), 
		"reload": Rect2(v.x - 92, v.y - 196, 58, 58), 
		"pause": Rect2(v.x / 2 - 24, 8, 48, 36), 
	}

func _input(event: InputEvent) -> void :
	if screen != "play": return
	if event is InputEventMouseMotion or (event is InputEventScreenDrag):
		aim = event.position
		queue_redraw()
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_handle_press(event.position, event.pressed)
	if event is InputEventScreenTouch:
		_handle_press(event.position, event.pressed)

func _handle_press(pos: Vector2, pressed: bool) -> void :
	aim = pos
	if pressed:
		if paused: return
		var br: = btn_rects()
		if br.pause.has_point(pos):
			paused = true
			show_screen("pause")
			return
		if br.cover.has_point(pos):
			cover = not cover
			if not cover: steady_t = 0.8
			audio.play("beep")
			return
		if br.reload.has_point(pos):
			start_reload()
			return
		if not defuse.is_empty():
			defuse_tap(pos)
			return
		if br.fire.has_point(pos) or not _on_any_button(pos):
			firing = true
			fire()
	else:
		firing = false

func _on_any_button(pos: Vector2) -> bool:
	var br: = btn_rects()
	for k in br.keys():
		if br[k].has_point(pos): return true
	return false


var fg: K9FG

func draw_scene(bg: String, v: Vector2) -> void :
	draw_rect(Rect2(Vector2.ZERO, v), PAL.sky_b)
	draw_rect(Rect2(Vector2.ZERO, Vector2(v.x, v.y * 0.62)), PAL.sky_a)
	var horizon: = v.y * 0.62
	var R: = func(x, y, w, h, c): draw_rect(Rect2(x * v.x, y * v.y, w * v.x, h * v.y), c)
	match bg:
		"docks", "docks2":
			R.call(0, 0.3, 1, 0.32, PAL.far)
			for i in 6: R.call(0.05 + i * 0.17, 0.24 + (i % 2) * 0.03, 0.1, 0.4, PAL.far)
			R.call(0, horizon / v.y, 1, 0.4, PAL.mid)
			R.call(0.08, 0.48, 0.3, 0.16, PAL.mid)
			R.call(0.62, 0.46, 0.3, 0.18, PAL.mid)
			R.call(0.4, 0.42, 0.2, 0.1, Color("6e6247"))
			if bg == "docks2":
				R.call(0.3, 0.5, 0.22, 0.14, Color("5d5238"))
				R.call(0.55, 0.52, 0.18, 0.12, PAL.mid)
		"overwatch", "overwatch2", "aerie", "aerie2", "relay", "relay2":
			_mountain(v, 0.55, 0.22, PAL.far)
			_mountain(v, 0.68, 0.16, Color("9a8c68"))
			R.call(0, 0.68, 1, 0.34, PAL.mid)
			if bg.begins_with("relay"):
				var x: = v.x * 0.5
				draw_line(Vector2(x, v.y * 0.42), Vector2(x - v.x * 0.05, v.y * 0.68), PAL.mid, 4)
				draw_line(Vector2(x, v.y * 0.42), Vector2(x + v.x * 0.05, v.y * 0.68), PAL.mid, 4)
				draw_arc(Vector2(x, v.y * 0.42), v.x * 0.06, PI, TAU, 20, PAL.mid, 4)
			if bg.begins_with("aerie"):
				R.call(0.1, 0.55, 0.25, 0.13, Color("6e6247"))
				R.call(0.6, 0.5, 0.28, 0.18, Color("6e6247"))
		"hotel", "hotel2", "hotel3", "roof":
			for i in 5: R.call(0.02 + i * 0.2, 0.28, 0.14, 0.4, PAL.far)
			R.call(0, 0.68, 1, 0.34, PAL.mid)
			R.call(0.1, 0.4, 0.34, 0.28, Color("6e6247"))
			R.call(0.56, 0.42, 0.34, 0.26, Color("6e6247"))
			for r in 3:
				for c in 4:
					R.call(0.13 + c * 0.075, 0.43 + r * 0.08, 0.04, 0.05, PAL.near)
					R.call(0.59 + c * 0.075, 0.45 + r * 0.08, 0.04, 0.05, PAL.near)
			if bg == "roof":
				R.call(0, 0.6, 1, 0.4, Color("4a4130"))
		"rail", "rail2":
			R.call(0, 0.7, 1, 0.32, PAL.mid)
			for i in 3: draw_line(Vector2(0, v.y * (0.74 + i * 0.06)), Vector2(v.x, v.y * (0.74 + i * 0.06)), PAL.near, 3)
			for i in 14: draw_line(Vector2(i * 0.08 * v.x, v.y * 0.72), Vector2(i * 0.08 * v.x, v.y * 0.84), PAL.near, 2)
			R.call(0.05, 0.5, 0.4, 0.2, Color("6e6247"))
			R.call(0.55, 0.48, 0.4, 0.22, Color("5d5238"))
			for cx in [0.12, 0.32, 0.62, 0.82]: draw_circle(Vector2(cx * v.x, 0.72 * v.y), 0.028 * min(v.x, v.y), PAL.ink)
		"vault", "vault2", "vault3":
			draw_rect(Rect2(Vector2.ZERO, v), Color("a89a78"))
			for i in 5: R.call(0.08 + i * 0.2, 0.15, 0.06, 0.55, PAL.mid)
			R.call(0, 0.62, 1, 0.4, Color("4a4130"))
			R.call(0.35, 0.35, 0.3, 0.3, PAL.near)
			R.call(0.37, 0.37, 0.26, 0.26, Color("5d5238"))
		"canyon", "canyon2":
			_tri(v, Vector2(-0.05, 0.7), Vector2(0.45, 0.7), Vector2(0.2, 0.25), PAL.far)
			_tri(v, Vector2(0.55, 0.7), Vector2(1.05, 0.7), Vector2(0.8, 0.2), PAL.far)
			R.call(0, 0.72, 1, 0.3, PAL.mid)
			R.call(0.35, 0.6, 0.3, 0.12, Color("6e6247"))
		"exchange", "exchange2":
			draw_rect(Rect2(Vector2.ZERO, v), Color("b3a58a"))
			for i in 4: R.call(0.05 + i * 0.25, 0.2, 0.12, 0.42, PAL.mid)
			R.call(0, 0.64, 1, 0.38, Color("4a4130"))
			R.call(0.15, 0.52, 0.28, 0.12, Color("5d5238"))
			R.call(0.58, 0.5, 0.3, 0.14, Color("5d5238"))

func _mountain(v: Vector2, base: float, peak: float, c: Color) -> void :
	var pts: = PackedVector2Array()
	pts.append(Vector2(-0.1 * v.x, base * v.y))
	for i in 7:
		pts.append(Vector2((i / 6.0 * 1.2 - 0.1) * v.x, (base - (peak if i % 2 else peak * 0.4) - 0.03 * i) * v.y))
	pts.append(Vector2(1.1 * v.x, base * v.y))
	draw_colored_polygon(pts, c)

func _tri(v: Vector2, a: Vector2, b: Vector2, c: Vector2, col: Color) -> void :
	draw_colored_polygon(PackedVector2Array([Vector2(a.x * v.x, a.y * v.y), Vector2(b.x * v.x, b.y * v.y), Vector2(c.x * v.x, c.y * v.y)]), col)

func _draw() -> void :
	if screen != "play": return
	var v: = vp()
	sway_t += get_process_delta_time()
	var sx: = randf_range(-1, 1) * shake * 9 + sin(sway_t * 0.6) * 2
	var sy: = randf_range(-1, 1) * shake * 9 + cos(sway_t * 0.83) * 1.6
	draw_set_transform(Vector2(sx, sy), 0, Vector2.ONE)
	draw_scene(stop.get("bg", "docks"), v)
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)

func draw_fg(canvas: CanvasItem) -> void :
	if screen != "play": return
	var v: = vp()
	var font: = ThemeDB.fallback_font

	var act: int = ((wave - 1) % 3) + 1 if holdout else mission.get("act", 1)
	canvas.draw_rect(Rect2(Vector2.ZERO, v), K9Data.ACT_GRADES.get(act, K9Data.ACT_GRADES[1]))

	if muzzle_t > 0:
		canvas.draw_circle(Vector2(v.x * 0.6, v.y * 0.8), min(v.x, v.y) * 0.3, Color(1, 0.75, 0.35, 0.28 * (muzzle_t / 0.06)))

	for p in parts:
		var a: float = 1.0 - p.t / p.life
		if p.kind == "tracer":
			canvas.draw_line(p.pos, p.pos2, Color(0.76, 0.23, 0.13, 0.85 * a) if p.enemy else Color(1, 0.69, 0.23, 0.9 * a), 2.5)
		elif p.kind == "shell":
			canvas.draw_circle(p.pos, p.r, Color(0.91, 0.52, 0.05, a))
		else:
			canvas.draw_circle(p.pos, p.r * a, Color(0.09, 0.08, 0.06, a))

	if not scoped and not cover:
		_draw_gun(canvas, v)

	if scoped and not cover:
		var r: float = min(v.x, v.y) * 0.42
		var pts: = PackedVector2Array()
		for i in 33:
			var ang: = TAU * i / 32.0
			pts.append(aim + Vector2(cos(ang), sin(ang)) * r)
		canvas.draw_arc(aim, r, 0, TAU, 48, PAL.ink, 3.0, true)
		canvas.draw_line(aim + Vector2( - r, 0), aim + Vector2(r, 0), Color(0.09, 0.08, 0.06, 0.6), 1.5)
		canvas.draw_line(aim + Vector2(0, - r), aim + Vector2(0, r), Color(0.09, 0.08, 0.06, 0.6), 1.5)

	if cover:
		canvas.draw_rect(Rect2(Vector2(0, v.y * 0.62), Vector2(v.x, v.y * 0.38)), PAL.ink)
		canvas.draw_string(font, Vector2(v.x / 2 - 110, v.y * 0.7), "IN COVER - tap COVER to pop up", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, PAL.amber)

	if not cover and defuse.is_empty():
		var steady_mul: = 0.35 if steady_t > 0 else 1.0
		var spread: float = wpn.get("spread", 8.0) * (1.0 + bloom * 2.2) * (0.45 if scoped else 1.0) * steady_mul
		var on_head: = false
		for e in enemies:
			if e.alive() and aim.distance_to(e.head_pos) < e.head_r * 1.15: on_head = true
		var cc: Color = Color("ff5a3c") if on_head else (Color("fff4dc") if steady_t > 0 else PAL.amber2)
		var r2: float = max(6.0, spread) + 4
		canvas.draw_line(aim + Vector2( - r2 - 8, 0), aim + Vector2( - r2, 0), cc, 2)
		canvas.draw_line(aim + Vector2(r2, 0), aim + Vector2(r2 + 8, 0), cc, 2)
		canvas.draw_line(aim + Vector2(0, - r2 - 8), aim + Vector2(0, - r2), cc, 2)
		canvas.draw_line(aim + Vector2(0, r2), aim + Vector2(0, r2 + 8), cc, 2)

	if not defuse.is_empty():
		_draw_defuse(canvas, v, font)

	var br: = btn_rects()
	_draw_circle_btn(canvas, br.fire, "FIRE", false)
	_draw_circle_btn(canvas, br.cover, "COVER", cover)
	_draw_circle_btn(canvas, br.reload, "RLD", reloading)
	canvas.draw_rect(br.pause, Color(0.09, 0.08, 0.06, 0.55))
	canvas.draw_string(font, br.pause.position + Vector2(12, 24), "| |", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, PAL.paper)

	for sp in score_pops:
		canvas.draw_string(font, sp.pos, sp.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1, 0.42, 0.3, 1 - sp.t / 0.75) if sp.red else Color(1, 0.69, 0.23, 1 - sp.t / 0.75))

	if hp > 0 and hp < 30:
		canvas.draw_rect(Rect2(Vector2.ZERO, v), Color(0.76, 0.23, 0.13, 0.1 + 0.08 * sin(Time.get_ticks_msec() / 280.0)))

func _draw_gun(canvas: CanvasItem, v: Vector2) -> void :
	var s: float = min(v.x, v.y) * 0.24
	var gx: float = v.x * 0.62 + gun_kick * 14
	var gy: float = v.y * 0.99 + gun_kick * 8
	var ang: float = - PI / 2 + 0.35 - gun_kick * 0.18
	var dir: = Vector2(cos(ang), sin(ang))
	var perp: = Vector2( - dir.y, dir.x)
	var base: = Vector2(gx, gy)
	var tip: = base + dir * s * (0.62 if wpn.get("kind") == "sniper" else 0.45)
	var wdt: = s * 0.09
	var pts: = PackedVector2Array([base + perp * wdt, base - perp * wdt, tip - perp * wdt * 0.7, tip + perp * wdt * 0.7])
	canvas.draw_colored_polygon(pts, PAL.ink)
	if muzzle_t > 0:
		var fl: = tip + dir * s * 0.2 * randf_range(0.7, 1.2)
		canvas.draw_colored_polygon(PackedVector2Array([tip + perp * wdt, tip - perp * wdt, fl]), Color(1, 0.69, 0.23, muzzle_t / 0.06))

func _draw_circle_btn(canvas: CanvasItem, rect: Rect2, label: String, active: bool) -> void :
	var c: = rect.get_center()
	var r: float = rect.size.x / 2
	canvas.draw_circle(c, r, Color(0.91, 0.52, 0.05, 0.6) if active else Color(0.09, 0.08, 0.06, 0.55))
	canvas.draw_arc(c, r, 0, TAU, 32, Color(0, 0, 0, 0.65), 3.0, true)
	canvas.draw_string(ThemeDB.fallback_font, c + Vector2( - label.length() * 4.2, 5), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 13 if label.length() < 4 else 15, PAL.paper)

func _draw_defuse(canvas: CanvasItem, v: Vector2, font: Font) -> void :
	canvas.draw_rect(Rect2(Vector2.ZERO, v), Color(0.09, 0.08, 0.06, 0.55))
	var lay: = defuse_layout()
	canvas.draw_rect(Rect2(lay.bx, lay.by, lay.bw, lay.bh), Color("e8e0cd"))
	canvas.draw_rect(Rect2(lay.bx, lay.by, lay.bw, lay.bh), PAL.ink, false, 3.0)
	canvas.draw_string(font, Vector2(lay.bx + 16, lay.by + 24), "SCUTTLE CHARGE - ROUND %d/%d" % [defuse.round, defuse.rounds], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, PAL.ink)
	var tp: float = defuse.timer / defuse.max_time
	canvas.draw_rect(Rect2(lay.bx + 16, lay.by + 34, (lay.bw - 32), 10), Color(0, 0, 0, 0.2))
	canvas.draw_rect(Rect2(lay.bx + 16, lay.by + 34, (lay.bw - 32) * tp, 10), PAL.amber if tp > 0.35 else PAL.red)
	for i in defuse.wires:
		var wx: float = lay.x0 + i * lay.dw
		var cut: bool = i in defuse.cuts
		var col: Color = Color(0, 0, 0, 0.2) if cut else K9Data.WIRE_COLORS[i % K9Data.WIRE_COLORS.size()]
		canvas.draw_line(Vector2(wx, lay.y0), Vector2(wx, lay.y1), col, 2 if cut else 6)
		if defuse.phase == "show" and defuse.show_idx < defuse.seq.size() and defuse.seq[defuse.show_idx] == i and fmod(defuse.show_t, 0.7) < 0.35:
			canvas.draw_line(Vector2(wx, lay.y0), Vector2(wx, lay.y1), Color(1, 0.69, 0.23, 0.75), 10)
		canvas.draw_string(font, Vector2(wx - 8, lay.y1 + 18), "W%d" % (i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, PAL.ink)
	var msg: = "MEMORIZE THE ORDER" if defuse.phase == "show" else "CUT: W%d (%d/%d)" % [defuse.seq[defuse.cuts.size()] + 1, defuse.cuts.size(), defuse.seq.size()]
	canvas.draw_string(font, Vector2(lay.bx + 16, lay.by + lay.bh - 14), msg, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, PAL.red)


func fmt_time(ms: int) -> String:
	var s: = ms / 1000
	return "%d:%02d" % [s / 60, s % 60]

func mission_complete() -> void :
	if over: return
	over = true
	audio.ambient(false)
	audio.play("win")
	var acc: float = float(hits) / shots if shots > 0 else 0.0
	var stars: = 1
	if acc >= 0.55: stars += 1
	var has_stealth: = false
	for st in mission.stops:
		if st.get("stealth", false): has_stealth = true
	if dead_star and ( not has_stealth or stealth_star): stars += 1
	var cr: int = mission.reward + stars * 50
	SAVE.credits += cr
	var prev: Dictionary = SAVE.missions.get(mission.id, {})
	SAVE.missions[mission.id] = {"stars": max(prev.get("stars", 0), stars)}
	if m_idx == K9Data.MISSIONS.size() - 1: SAVE.elite = true
	persist()
	var ending: String = K9Data.ENDING if m_idx == K9Data.MISSIONS.size() - 1 else ""
	show_debrief(true, stars, acc, cr, ending)

func mission_fail(why: String) -> void :
	if over: return
	over = true
	audio.ambient(false)
	audio.play("lose")
	var acc: float = float(hits) / shots if shots > 0 else 0.0
	show_debrief(false, 0, acc, 0, "", why)

func holdout_end() -> void :
	if over: return
	over = true
	audio.ambient(false)
	audio.play("lose")
	var acc: float = float(hits) / shots if shots > 0 else 0.0
	var cr: int = wave * 15 + kills * 2
	SAVE.credits += cr
	if wave > SAVE.holdout_best: SAVE.holdout_best = wave
	persist()
	show_debrief(false, 0, acc, cr, "", "DOWN ON WAVE %d - best: wave %d" % [wave, SAVE.holdout_best])

func show_debrief(won: bool, stars: int, acc: float, cr: int, ending: = "", why: = "") -> void :
	var deb = screens.debrief
	deb.get_meta("stamp").text = "MISSION COMPLETE" if won else ("RUN OVER" if holdout else "MISSION FAILED")
	deb.get_meta("title").text = mission.title if won else why
	deb.get_meta("stars").text = ("★".repeat(stars) + "☆".repeat(3 - stars)) if won else ("WAVE %d" % wave if holdout else "-")
	deb.get_meta("rows").text = "Accuracy %d%%   Headshots %d   Time %s   +%d CR" % [int(acc * 100), headshots, fmt_time(Time.get_ticks_msec() - t0), cr]
	deb.get_meta("ending").text = ending
	deb.get_meta("ending").visible = ending != ""
	show_screen("debrief")
