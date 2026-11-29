extends Node
## Windage trailer, edited to its own score (assets/music/trailer.wav, 100 BPM).
## Every cut happens on a cue from tools/sfx/make_trailer_music.py. The clock is the frame
## counter (Movie Maker runs at a fixed 60 fps), so picture and music stay locked together
## even through slow motion.
## Record with tools/record_trailer.ps1 (1920x1080: the 640x360 game drawn at 3x).

const FPS := 60.0
# cue sheet - must match make_trailer_music.py
const T_RISER1 := 3.6
const T_IMPACT1 := 6.0
const T_GROOVE := 8.4
const T_BUILD := 27.0
const T_DROP := 30.6
const T_BOOM2 := 31.2
const T_RISER2 := 32.4
const T_IMPACT2 := 34.8
const T_END := 38.4
const LENGTH := 45.0

var main: Node
var rv: Node2D
var cam: Camera2D
var root: Control
var bars: Array[ColorRect] = []
var _f0 := 0


func run(m: Node) -> void:
	main = m
	rv = main.range_view
	_f0 = Engine.get_process_frames()
	_setup()

	# ---------------------------------------------------------------- cold open
	_stage({"act": 4, "frontier": 15, "lane": 15, "type": "paper", "wind": -3.0, "aim": 40})
	Game.shot_timer = -999.0  # hold fire until the hero shot
	_ui(false)
	_letterbox(true)
	_frame(Vector2(60, 168), 3)
	_caption("Breathe.", 0.8, 2.0)
	_caption("Aim.", 2.1, 3.4)
	await _until(T_RISER1)
	await _bullet_cam(T_IMPACT1)

	# ---------------------------------------------------------------- logo slam
	_flash()
	_logo_card(T_GROOVE)
	await _until(T_GROOVE)

	# ---------------------------------------------------------------- montage
	_card("TRAIN", T_GROOVE, T_GROOVE + 0.6)
	await _until(T_GROOVE + 0.6)
	_stage({"act": 1, "frontier": 3, "lane": 0, "type": "paper", "aim": 16, "handling": 34})
	_frame_target(3)
	_fire()
	await _until(10.8)
	# record banner, full game view
	_letterbox(false)
	_ui(true)
	_frame(Vector2(320, 180), 1)
	_stage({"act": 1, "frontier": 2, "lane": 2, "type": "paper", "aim": 16, "handling": 34})
	await _until(11.1)
	_unlock(3)
	await _until(12.6)

	_card("READ THE WIND", 12.6, 13.2)
	await _until(13.2)
	_ui(false)
	_letterbox(true)
	_stage({"act": 2, "frontier": 7, "lane": 6, "type": "steel", "wind": -15.0, "aim": 26, "handling": 34, "steady": 14})
	_frame(Vector2(170, 140), 3)  # windsock snapping in a gust
	await _until(14.4)
	_frame(Vector2(430, 112), 2)  # curving shots ringing steel
	_fire()
	await _until(16.2)

	_card("COMPETE", 16.2, 16.8)
	await _until(16.8)
	_letterbox(false)
	_ui(true)
	_frame(Vector2(320, 180), 1)
	_stage({"act": 2, "frontier": 7, "lane": 6, "type": "steel", "aim": 40, "steady": 30})
	Game.event_cooldown.clear()
	Game.enter_event("county")
	Game.away_left = 0.35
	await _until(19.2)
	_clear_result()

	_card("MASTER EVERY TARGET", 19.2, 19.8)
	await _until(19.8)
	_ui(false)
	_letterbox(true)
	_stage({"act": 3, "frontier": 10, "lane": 3, "type": "clay", "aim": 34, "handling": 34, "ammo": "tracer"})
	_frame_target(3)
	_fire()
	await _until(21.0)
	_stage({"act": 3, "frontier": 10, "lane": 3, "type": "steel", "aim": 34, "handling": 34, "ammo": "heavy"})
	_frame_target(3)
	_fire()
	await _until(22.2)
	_stage({"act": 4, "frontier": 13, "lane": 5, "type": "mover", "aim": 40, "handling": 34, "ammo": "gold"})
	Game.equip("rifle_gold")
	_frame_target(3)
	_fire()
	await _until(23.4)

	_card("LOOK THE PART", 23.4, 24.0)
	await _until(24.0)
	_stage({"act": 4, "frontier": 13, "lane": 5, "type": "paper", "aim": 40, "handling": 30})
	_frame(Vector2(60, 168), 3)
	var looks := [
		["outfit_club", "rifle_walnut", "acc_sweatband"],
		["outfit_hunter", "rifle_camo", "acc_gloves"],
		["outfit_arctic", "rifle_neon", "acc_headband"],
		["outfit_default", "rifle_gold", "acc_champcap"],
		["outfit_pro", "rifle_gold", "acc_shades"],
	]
	for i in looks.size():
		var l: Array = looks[i]
		Game.equip(l[0])
		Game.equip(l[1])
		Game.equip(l[2])
		_flash(0.35)
		_fire()
		await _until(24.0 + (i + 1) * 0.6)

	# ---------------------------------------------------------------- build: one cut per beat
	var cuts := [
		[{"act": 3, "frontier": 10, "lane": 3, "type": "paper", "ammo": "tracer"}, "target", 3],
		[{"act": 2, "frontier": 7, "lane": 6, "type": "steel", "wind": 12.0}, Vector2(430, 112), 2],
		[{"act": 3, "frontier": 10, "lane": 3, "type": "clay", "ammo": "tracer"}, "target", 3],
		[{"act": 4, "frontier": 13, "lane": 5, "type": "mover", "ammo": "gold"}, "target", 3],
		[{"act": 3, "frontier": 10, "lane": 3, "type": "steel"}, "target", 3],
		[{"act": 4, "frontier": 13, "lane": 5, "type": "paper", "ammo": "gold"}, Vector2(60, 168), 3],
	]
	for i in cuts.size():
		var c: Array = cuts[i]
		var cfg: Dictionary = c[0]
		cfg.aim = 40
		cfg.handling = 36
		_stage(cfg)
		if c[1] is String:
			_frame_target(c[2])
		else:
			_frame(c[1], c[2])
		_fire()
		await _until(T_BUILD + (i + 1) * 0.6)

	# ---------------------------------------------------------------- drop + finale
	_card("ALL THE WAY TO", T_DROP, T_BOOM2)
	await _until(T_BOOM2)
	_card("THE WORLD CHAMPIONSHIP", T_BOOM2, T_RISER2, true)
	await _until(T_RISER2)
	_stage({"act": 4, "frontier": 15, "lane": 15, "type": "paper", "wind": -2.0, "aim": 40})
	Game.equip("outfit_pro")
	Game.equip("rifle_gold")
	Game.equip("acc_shades")
	Game.shot_timer = -999.0
	_frame(Vector2(60, 168), 3)
	await _bullet_cam(T_IMPACT2)
	_flash()
	Game.shot_timer = -999.0
	_letterbox(false)
	_ui(true)
	_frame(Vector2(320, 180), 1)  # the whole game in frame for the payoff
	rv.banner("WORLD CHAMPION!", Art.GOLD)
	rv.confetti(200)
	await _until(T_END)

	# ---------------------------------------------------------------- end card
	_end_card()
	await _until(LENGTH)
	get_tree().quit()


# ======================================================================== setup

func _setup() -> void:
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	get_window().content_scale_size = Vector2i(640, 360)
	# the recording mixes at full volume regardless of the player's saved settings
	Prefs.master = 1.0
	Prefs.music = 0.9
	Prefs.sfx = 0.55
	Prefs.shake = true
	Prefs.apply()
	Game.no_save = true
	Game.reset_state()
	main.front.tips_enabled = false
	for a in Game.ACHIEVEMENTS:
		Game.achieved[a.id] = true  # all cosmetics available, no toasts
	for k in ["bipod", "hand", "spotter", "coach"]:
		Game.levels[k] = 1
	Game.levels.paper = 10
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	root = Control.new()
	root.theme = UITheme.build()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)
	for y in [0, 338]:
		var b := ColorRect.new()
		b.color = Color.BLACK
		b.position = Vector2(0, y)
		b.size = Vector2(640, 22)
		b.visible = false
		root.add_child(b)
		bars.append(b)
	cam = Camera2D.new()
	main.add_child(cam)
	cam.make_current()
	# the score drives the edit: start it on frame one at full level
	Sfx._music.stream = load("res://assets/music/trailer.wav")
	Sfx._music.volume_db = 0.0
	Sfx._music.play()


## Block until the trailer clock (frames / 60) reaches t seconds.
func _until(t: float) -> void:
	while (Engine.get_process_frames() - _f0) / FPS < t:
		await get_tree().process_frame


func _ui(on: bool) -> void:
	main.ui.visible = on


func _letterbox(on: bool) -> void:
	for b in bars:
		b.visible = on


## Point the camera. Zoom is always a whole number so pixels stay square and crisp,
## and the view is clamped to the range so nothing outside it ever shows.
func _frame(p: Vector2, zoom: int) -> void:
	cam.zoom = Vector2(zoom, zoom)
	cam.position = _clamp(p, zoom)


func _clamp(p: Vector2, zoom: int) -> Vector2:
	if zoom <= 1:
		return Vector2(320, 180)
	var hw := 320.0 / zoom
	var hh := 180.0 / zoom
	return Vector2(clampf(p.x, hw, 640 - hw), clampf(p.y, hh, 200 - hh)).round()


func _frame_target(zoom: int) -> void:
	if rv.target:
		_frame(rv.face_center(), zoom)


## Reset the game into a specific moment: act, record, lane, target type, wind, ammo, stats.
func _stage(c: Dictionary) -> void:
	_clean()
	Game.away = {}
	Game.act = int(c.get("act", 1))
	main._update_act_label()
	Game.frontier = int(c.get("frontier", 0))
	Game.set_lane(int(c.get("lane", 0)))
	var aim: int = c.get("aim", 20)
	Game.stats.aim = {"lvl": aim, "xp": 0.0}
	Game.stats.handling = {"lvl": int(c.get("handling", 24)), "xp": 0.0}
	Game.stats.steadiness = {"lvl": int(c.get("steady", 25)), "xp": 0.0}
	Game.stats.fieldcraft = {"lvl": 20, "xp": 0.0}
	Game.levels.scope = 4 if Game.act >= 3 else (2 if Game.act == 2 else 1)
	Game.levels.rifle = Game.act
	Game.levels.bolt = 8
	var w: float = c.get("wind", 0.0)
	Game.wind = w
	Game._wind_target = w
	Game._wind_timer = 999.0
	if c.has("ammo"):
		Game.ammo_unlocked[c.ammo] = true
		Game.loaded = c.ammo
		Game.rounds = Game.BATCH
	else:
		Game.loaded = ""
		Game.rounds = 0
	var type: String = c.get("type", "paper")
	Game.target_type = type
	Game.current_type = type
	Game.target_max = Game.durability(type)
	Game.target_hp = Game.target_max
	Game.shot_timer = 0.0
	Game.target_ready.emit()


## Hide leftover effects/texts between cuts so every shot starts clean. (Hidden, not freed:
## their own tweens are still running and will free them when they finish.)
func _clean() -> void:
	for n in rv.fx_layer.get_children():
		n.visible = false
	for n in rv.text_layer.get_children():
		if n != rv.hover_label:
			n.visible = false


func _fire() -> void:
	if Game.target_hp > 0 and Game.away.is_empty():
		Game.shot_timer = Game.shot_interval()  # fires this frame


func _unlock(i: int) -> void:
	Game.frontier = i
	Game.set_lane(i)
	Game.lane_unlocked.emit(i)


func _clear_result() -> void:
	if main.result_card:
		main.result_card.queue_free()
		main.result_card = null
	main._result_queue.clear()


## Slow-motion bullet cam: guaranteed bullseye, camera rides the round downrange,
## landing exactly on the music's impact cue.
func _bullet_cam(t_impact: float) -> void:
	var start := (Engine.get_process_frames() - _f0) / FPS
	var travel := t_impact - start
	var flight := clampf(Game.distance / 900.0, 0.07, 0.6)
	Engine.time_scale = flight / travel
	Game.force_bull = true
	Game.shot_timer = Game.shot_interval()
	await get_tree().process_frame
	var from: Vector2 = rv.MUZZLE
	var to: Vector2 = rv.face_center()
	while true:
		var now := (Engine.get_process_frames() - _f0) / FPS
		var k := clampf((now - start) / travel, 0.0, 1.0)
		var z := 2 if k < 0.75 else 3
		var e := k * k * (3.0 - 2.0 * k)  # ease in-out
		cam.zoom = Vector2(z, z)
		cam.position = _clamp(from.lerp(to, e), z)
		if k >= 1.0:
			break
		await get_tree().process_frame
	Engine.time_scale = 1.0


# ======================================================================== graphics

func _flash(strength := 1.0) -> void:
	var f := ColorRect.new()
	f.color = Color(1, 1, 1, strength)
	f.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(f)
	var tw := create_tween().set_ignore_time_scale(true)
	tw.tween_property(f, "color:a", 0.0, 0.25)
	tw.tween_callback(f.queue_free)


func _caption(text: String, t0: float, t1: float) -> void:
	var p := PanelContainer.new()
	p.add_child(Art.label(text, Art.PAPER, 22))
	p.reset_size()
	p.position = Vector2(round(320 - p.get_combined_minimum_size().x / 2.0), 292)
	_show_at(p, t0, t1)


## Full-screen title card that slams in on the beat.
func _card(text: String, t0: float, t1: float, big := false) -> void:
	var c := Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color("#191426")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.add_child(bg)
	var l := Art.label(text, Art.GOLD, 33)
	var sz := l.get_minimum_size()
	l.position = Vector2(round(320 - sz.x / 2.0), round(180 - sz.y / 2.0))
	l.pivot_offset = sz / 2.0
	l.scale = Vector2(1.35, 1.35)
	c.add_child(l)
	_show_at(c, t0, t1, func():
		var tw := l.create_tween().set_ignore_time_scale(true)
		tw.tween_property(l, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT))


func _logo_card(t1: float) -> void:
	var c := Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(c)
	var bg := ColorRect.new()
	bg.color = Color("#191426")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.add_child(bg)
	var tex := Art.ui("logo")
	var logo := TextureRect.new()
	logo.texture = tex
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_SCALE
	logo.size = tex.get_size() * 3
	logo.position = Vector2(round(320 - tex.get_width() * 1.5), 110)
	logo.pivot_offset = logo.size / 2.0
	logo.scale = Vector2(1.5, 1.5)
	c.add_child(logo)
	var tag := Art.label("Read the wind.  Push the record.", Art.PAPER, 22)
	tag.position = Vector2(round(320 - tag.get_minimum_size().x / 2.0), 228)
	tag.modulate.a = 0.0
	c.add_child(tag)
	var tw := logo.create_tween().set_ignore_time_scale(true)
	tw.tween_property(logo, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(tag, "modulate:a", 1.0, 0.4)
	_free_at(c, t1)


func _end_card() -> void:
	var c := Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.modulate.a = 0.0
	root.add_child(c)
	var bg := ColorRect.new()
	bg.color = Color("#191426")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.add_child(bg)
	var tex := Art.ui("logo")
	var logo := TextureRect.new()
	logo.texture = tex
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_SCALE
	logo.size = tex.get_size() * 3
	logo.position = Vector2(round(320 - tex.get_width() * 1.5), 84)
	c.add_child(logo)
	var tag := Art.label("Read the wind.  Push the record.", Art.PAPER, 22)
	tag.position = Vector2(round(320 - tag.get_minimum_size().x / 2.0), 202)
	c.add_child(tag)
	var cta := Art.label("Play free on itch.io", Art.GOLD, 22)
	cta.position = Vector2(round(320 - cta.get_minimum_size().x / 2.0), 240)
	cta.modulate.a = 0.0
	c.add_child(cta)
	var tw := c.create_tween().set_ignore_time_scale(true)
	tw.tween_property(c, "modulate:a", 1.0, 0.5)
	tw.tween_interval(0.6)
	tw.tween_property(cta, "modulate:a", 1.0, 0.4)
	# fade the picture out with the music's last second
	tw.tween_interval(LENGTH - T_END - 2.6)
	tw.tween_property(c, "modulate", Color(0, 0, 0, 1), 1.0)


## Add `node` at t0 and remove it at t1 (trailer clock). `on_show` runs once it's in the tree.
func _show_at(node: Control, t0: float, t1: float, on_show: Callable = Callable()) -> void:
	await _until(t0)
	root.add_child(node)
	if on_show.is_valid():
		on_show.call()
	_free_at(node, t1)


func _free_at(node: Node, t: float) -> void:
	await _until(t)
	if is_instance_valid(node):
		node.queue_free()
