extends Control
## Event minigame: the player shoots the match through a scope instead of waiting.
## The view sways; click or press Space when the crosshair sits on the black.
## The black is sized from the hit chance locked in at entry, so firing at random scores
## about what the old background simulation did, and good timing scores more.

signal finished

const C := Vector2(320, 150)      ## scope centre on screen
const SCOPE_R := 78.0
const SHOT_TIME := 5.0            ## a shot fires on its own after this long
const COOLDOWN := 0.45            ## bolt cycle between shots

var ev: Dictionary
var p := 0.5
var n := 10
var shot := 0
var hits := 0
var hit_r := 12.0                 ## radius of the scoring black, in pixels
var amp := 30.0                   ## sway size
var t := 0.0
var shot_t := 0.0
var cool := 0.0
var kick := 0.0
var phase := 0.0
var holes: Array[Vector2] = []
var done := false
var field_col := Color("#5a9a45")
var sky_col := Color("#8cc2f2")

var lens: Node2D                  ## clips the view to the circle
var view: Node2D                  ## what you see through the scope
var reticle: Node2D               ## rim, crosshair and wind flag, drawn on top
var title: Label
var score: Label
var hint: Label
var timer_bar: ProgressBar


func setup(event: Dictionary, hit_p: float, steadiness: int) -> void:
	ev = event
	p = clampf(hit_p, 0.02, 0.97)
	n = int(ev.shots)
	phase = randf() * 100.0
	amp = clampf(34.0 - steadiness * 0.35, 18.0, 34.0)  # steadier hands sway less
	# size the black so that firing at a random moment hits with probability p
	var d: Array[float] = []
	var k := 0.0
	while k < 60.0:
		d.append(_sway(k).length())
		k += 0.05
	d.sort()
	hit_r = maxf(2.0, d[int(p * (d.size() - 1))])
	match Game.venue_id():
		"desert":
			field_col = Color("#e0b273")
			sky_col = Color("#f6dcbc")
		"mountain":
			field_col = Color("#cbb760")
		"winter", "holiday":
			field_col = Color("#dbe5f3")
			sky_col = Color("#9caecc")


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	lens = Node2D.new()
	lens.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	lens.draw.connect(func(): lens.draw_circle(C, SCOPE_R, Color.WHITE))
	add_child(lens)
	view = Node2D.new()
	view.draw.connect(_draw_view)
	lens.add_child(view)
	reticle = Node2D.new()
	reticle.draw.connect(_draw_reticle)
	add_child(reticle)
	title = _label("", "Gold", Vector2(0, 26))
	score = _label("", "", Vector2(0, 244))
	hint = _label("Click or press SPACE when the crosshair is on the black", "Muted", Vector2(0, 258))
	timer_bar = ProgressBar.new()
	timer_bar.theme_type_variation = "BarYellow"
	timer_bar.show_percentage = false
	timer_bar.max_value = 1.0
	timer_bar.position = Vector2(C.x - 60, C.y + SCOPE_R + 6)
	timer_bar.size = Vector2(120, 6)
	add_child(timer_bar)
	var auto := Button.new()
	auto.text = "AUTO-FINISH"
	auto.theme_type_variation = "Tab"
	auto.custom_minimum_size = Vector2(90, 15)
	auto.position = Vector2(C.x - 45, 276)
	auto.focus_mode = Control.FOCUS_NONE
	auto.pressed.connect(_auto_finish)
	add_child(auto)
	title.text = "%s  -  %dm" % [ev.name.to_upper(), int(ev.dist)]
	_update_text()


func _label(text: String, variation: String, pos: Vector2) -> Label:
	var l := Label.new()
	l.text = text
	l.theme_type_variation = variation
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.position = pos
	l.size = Vector2(640, 12)
	add_child(l)
	return l


## Where the crosshair sits on the target (target-centred pixels).
func _sway(tt: float) -> Vector2:
	var u := tt + phase
	return amp * Vector2(0.72 * sin(u * 1.15) + 0.3 * sin(u * 2.7 + 1.3),
		0.6 * sin(u * 1.55 + 0.4) + 0.32 * sin(u * 3.1 + 2.2))


func _aim() -> Vector2:
	return _sway(t) + Vector2(0, -kick)


func _process(delta: float) -> void:
	if done:
		return
	t += delta
	cool -= delta
	kick = move_toward(kick, 0.0, delta * 50.0)
	if cool <= 0.0:
		shot_t += delta
		if shot_t >= SHOT_TIME:
			_fire()
	timer_bar.value = 1.0 - shot_t / SHOT_TIME
	view.queue_redraw()


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		_fire()
		accept_event()


func _unhandled_key_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_SPACE:
		_fire()
		get_viewport().set_input_as_handled()


func _fire() -> void:
	if done or cool > 0.0 or shot >= n:
		return
	var a := _aim()
	var hit := a.length() <= hit_r
	holes.append(a)
	shot += 1
	if hit:
		hits += 1
	Sfx.play("shot", 0.05)
	get_tree().create_timer(0.12).timeout.connect(func():
		if hit:
			Sfx.play("hit_paper")
		else:
			Sfx.play("miss"))
	kick = 14.0
	cool = COOLDOWN
	shot_t = 0.0
	_update_text()
	if shot >= n:
		done = true
		get_tree().create_timer(0.9).timeout.connect(_finish)


## Idle option: let the rest of the match play out the old way.
func _auto_finish() -> void:
	if done:
		return
	while shot < n:
		shot += 1
		if randf() < p:
			hits += 1
	done = true
	_finish()


func _finish() -> void:
	Game.finish_match(hits)
	finished.emit()
	queue_free()


func _update_text() -> void:
	var lead := ""
	for o in Game.away_field:
		if o.id != "":
			lead = "   -   Beat %s (about %d)" % [o.name, int(o.base)]
			break
	score.text = "Shot %d / %d     Hits %d%s" % [mini(shot + 1, n), n, hits, lead]


func _draw() -> void:
	draw_rect(Rect2(0, 0, 640, 360), Color(0.06, 0.05, 0.1, 0.86))
	draw_rect(Rect2(140, 22, 360, 16), Color(0.06, 0.05, 0.1, 0.9))   # behind the title
	draw_rect(Rect2(140, 240, 360, 54), Color(0.06, 0.05, 0.1, 0.9))  # behind the score and hint


## The range seen through the lens. It sways; the crosshair stays put.
func _draw_view() -> void:
	view.draw_rect(Rect2(C.x - SCOPE_R, C.y - SCOPE_R, SCOPE_R * 2.0, SCOPE_R * 2.0), field_col)
	view.draw_rect(Rect2(C.x - SCOPE_R, C.y - SCOPE_R, SCOPE_R * 2.0, SCOPE_R * 0.55), sky_col)
	var tc := (C - _aim()).round()
	var side := roundf(hit_r * 3.2)
	var ink := Color("#191426")
	var paper := Color("#fbf4e2")
	view.draw_rect(Rect2(tc.x - 3 - side / 2.0, tc.y + side / 2.0, 3, 80), Color("#9a6a48"))
	view.draw_rect(Rect2(tc.x + side / 2.0, tc.y + side / 2.0, 3, 80), Color("#9a6a48"))
	view.draw_rect(Rect2(tc - Vector2(side, side) / 2.0 - Vector2.ONE, Vector2(side, side) + Vector2(2, 2)), ink)
	view.draw_rect(Rect2(tc - Vector2(side, side) / 2.0, Vector2(side, side)), paper)
	view.draw_circle(tc, roundf(hit_r * 1.45), ink)
	view.draw_circle(tc, roundf(hit_r * 1.45) - 1.0, paper)
	view.draw_circle(tc, hit_r, Color("#2b2440"))
	view.draw_circle(tc, maxf(1.0, roundf(hit_r * 0.62)), ink)
	view.draw_circle(tc, maxf(1.0, roundf(hit_r * 0.6) - 1.0), Color("#2b2440"))
	view.draw_circle(tc, maxf(1.0, roundf(hit_r * 0.28)), Color("#f0604a"))
	for h in holes:
		var hp := (tc + h).round()
		var in_black := h.length() <= hit_r
		view.draw_rect(Rect2(hp - Vector2(1, 1), Vector2(2, 2)), paper if in_black else ink)


func _draw_reticle() -> void:
	var ink := Color("#191426")
	reticle.draw_arc(C, SCOPE_R, 0.0, TAU, 96, ink, 5.0)
	reticle.draw_arc(C, SCOPE_R - 3.0, 0.0, TAU, 96, Color("#4e536c"), 1.0)
	reticle.draw_rect(Rect2(C.x - SCOPE_R + 4, C.y, SCOPE_R - 10, 1), ink)
	reticle.draw_rect(Rect2(C.x + 6, C.y, SCOPE_R - 10, 1), ink)
	reticle.draw_rect(Rect2(C.x, C.y - SCOPE_R + 4, 1, SCOPE_R - 10), ink)
	reticle.draw_rect(Rect2(C.x, C.y + 6, 1, SCOPE_R - 10), ink)
	for k in [-30, -18, 18, 30]:
		reticle.draw_rect(Rect2(C.x + k - 1, C.y - 1, 2, 3), ink)
		reticle.draw_rect(Rect2(C.x - 1, C.y + k - 1, 3, 2), ink)
	reticle.draw_rect(Rect2(C.x, C.y, 1, 1), Color("#f0604a"))
	var w: float = float(ev.get("wind", 0.0))
	if w > 0.0:  # wind flag beside the scope
		var wx := C.x + SCOPE_R + 18
		reticle.draw_rect(Rect2(wx, C.y - 30, 2, 40), Color("#7a829c"))
		var len := 6.0 + w * 1.4
		reticle.draw_rect(Rect2(wx + 2, C.y - 30, len, 6), Color("#e8703a"))
		reticle.draw_rect(Rect2(wx + 2 + len * 0.5, C.y - 30, len * 0.25, 6), Color("#fbf4e2"))
		reticle.draw_string(get_theme_default_font(), Vector2(wx - 6, C.y + 22), "%d mph" % int(w),
			HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#b2bccf"))
