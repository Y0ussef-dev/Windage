extends Node2D
## The animated shooting range (640x200): layers, shooter, targets, bullets and effects.

const W := 640
const HORIZON := 118
const SHOOTER_POS := Vector2(8, 160)
const MUZZLE := Vector2(73, 173)
const EJECT := Vector2(55, 168)
const TIER_RADII := [10, 7, 5, 3]
const CLAY_W := [7, 5, 4, 3]
const RAIL_W := [44, 34, 24, 16]
const SOCK_ANCHOR := Vector2(162, 142)
const SOCK_W := 22

var fr: SpriteFrames
const ShooterRig := preload("res://scripts/shooter_rig.gd")

var shooter: Node2D
var spotter: AnimatedSprite2D
var coach: AnimatedSprite2D
var target: Sprite2D
var target_tier := -1
var target_label: Label
var hp_pips: Node2D
var clouds: Array[Sprite2D] = []
var cloud_speed: Array[float] = []
var fg: Node2D
var post_layer: Node2D
var target_layer: Node2D
var fx_layer: Node2D
var text_layer: Node2D
var shake := 0.0
var sock: AnimatedSprite2D
var view_type := "paper"
var desert := false
var alpine := false
var winter := false
var weather_kind := ""
var weather: Node2D
var fog: ColorRect
var _raining := false
var _shower_t := 20.0
var pedestal: Sprite2D
var mirage_mat: ShaderMaterial
var tint: CanvasModulate
var _tumble_cd := 6.0
var clays: Array = []
var festive := false        ## the Holiday Village
var gift_col := 0           ## wrapping paper of the current gift box
var rail: Sprite2D
var mover_base := Vector2.ZERO
var _mover_t := 0.0
var away_sign: Sprite2D
var grass: Array[AnimatedSprite2D] = []
var _sock_level := -1
var _sock_dir := 1.0
var posts: Array[Sprite2D] = []
var hovered := -1
var hover_label: Label
var _moving := false
var _shown_range := -1.0
var _shown_dist := -1.0


func _ready() -> void:
	fr = Art.frames(["spotter", "coach", "tumbleweed", "grass_desert", "grass_alpine", "grass_winter", "muzzle_flash", "smoke", "dust",
		"sparkle", "casing", "windsock_0", "windsock_1", "windsock_2", "grass"])
	_build()
	Game.shot_fired.connect(_on_shot)
	Game.target_ready.connect(_on_target_ready)
	Game.lane_unlocked.connect(_on_lane_unlocked)
	Game.streak_broken.connect(_on_streak_broken)
	Game.wind_arrived.connect(func():
		get_tree().create_timer(2.2).timeout.connect(func():
			banner("THE WIND PICKS UP", Art.SKY)
			float_text("Gusts lower your hit chance. Watch the windsock!", Vector2(320, 80), Art.PAPER)
			Sfx.play("gust", 0.0, 2.0)))
	Game.gust.connect(func(): Sfx.play("gust", 0.1, -2.0))
	Game.event_started.connect(func(_ev): _set_away(true))
	Game.event_finished.connect(_on_event_finished)
	Game.ammo_changed.connect(func():
		if Game.rounds == Game.BATCH and not Game.away.size():
			shooter.play("shooter_bolt")
			Sfx.play("bolt", 0.05))
	if not Game.away.is_empty():
		_set_away(true, false)
	if Game.target_hp > 0:
		_spawn_target(false)


func _add_sprite(tex: Texture2D, pos: Vector2, parent: Node = self) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = tex
	s.centered = false
	s.position = pos
	if parent == target and target != null:
		s.use_parent_material = true  # holes, clays and splashes shimmer with their target
	parent.add_child(s)
	return s


func _add_anim(anim: String, pos: Vector2, parent: Node = self, centered := false) -> AnimatedSprite2D:
	var a := AnimatedSprite2D.new()
	a.sprite_frames = fr
	a.centered = centered
	a.position = pos
	a.animation = anim
	parent.add_child(a)
	a.play(anim)
	return a


## Background art for the current act's range ("" = the original home range).
func _venue_bg(name: String) -> Texture2D:
	var vid: String = Game.venue_id()
	return Art.bg(name) if vid == "home" else Art.bg(vid + "/" + name)


func _build() -> void:
	desert = Game.is_twist("mirage")
	alpine = Game.is_twist("slope")
	winter = Game.venue_id() == "winter"
	festive = Game.venue_id() == "holiday"
	weather_kind = Game.venue().weather
	mirage_mat = ShaderMaterial.new()
	mirage_mat.shader = load("res://assets/shaders/mirage.gdshader")
	_add_sprite(_venue_bg("sky"), Vector2.ZERO)
	var cloud_pos := [Vector2(60, 18), Vector2(300, 40), Vector2(470, 10)]
	for i in (1 if desert else 3):  # the desert sky is nearly cloudless
		clouds.append(_add_sprite(Art.bg("cloud_%d" % (i + 1 if desert else i)), cloud_pos[i]))
		cloud_speed.append([2.0, 3.5, 1.4][i])
	var mtn := _venue_bg("mountains")
	var far := _add_sprite(mtn, Vector2(0, HORIZON - mtn.get_height() + 2))
	var trees := _venue_bg("treeline")
	_add_sprite(trees, Vector2(0, HORIZON - trees.get_height() + 2))
	_add_sprite(_venue_bg("ground"), Vector2(0, HORIZON))
	var berm := _add_sprite(_venue_bg("berm"), Vector2(330, HORIZON - 6))
	if desert:
		far.material = mirage_mat  # distant mesas shimmer in the heat
		berm.material = mirage_mat
	if desert or weather_kind != "":
		tint = CanvasModulate.new()  # dawn/dusk light, or the grey of a passing shower
		add_child(tint)

	post_layer = Node2D.new()
	add_child(post_layer)
	# wind flag
	_add_sprite(Art.sprite("pole"), Vector2(160, 142))
	sock = _add_anim("windsock_0", SOCK_ANCHOR - Vector2(1, 2))
	target_layer = Node2D.new()
	add_child(target_layer)
	if winter:
		# squall whiteout: hides the far field, sits behind the firing point
		fog = ColorRect.new()
		fog.color = Color(0.93, 0.95, 1.0, 0.0)
		fog.size = Vector2(W, 200)
		fog.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(fog)

	# firing point (foreground: this is what recoil shake moves, so edges never reveal)
	fg = Node2D.new()
	add_child(fg)
	_add_sprite(Art.sprite("deck"), Vector2(-2, 184), fg)
	if winter or festive:
		_add_sprite(Art.sprite("deck_snow"), Vector2(-2, 183), fg)
	if festive:
		_add_sprite(Art.sprite("deck_lights"), Vector2(-2, 177), fg)
	_add_sprite(Art.sprite("water_bottle"), Vector2(84, 175), fg)
	_add_sprite(Art.sprite("ammo_crate"), Vector2(90, 174), fg)
	spotter = _add_anim("spotter", Vector2(103, 168), fg)
	_add_sprite(Art.sprite("spotting_scope"), Vector2(116, 174), fg)
	coach = _add_anim("coach", Vector2(134, 167), fg)
	_update_staff()
	Game.bought.connect(func(_id, _l): _update_staff())
	shooter = ShooterRig.new()
	shooter.position = SHOOTER_POS
	fg.add_child(shooter)
	shooter.animation_finished.connect(_on_shooter_anim_done)
	away_sign = _add_sprite(Art.sprite("away_sign"), Vector2(36, 166), fg)
	away_sign.visible = false

	if desert:
		_add_sprite(Art.sprite("big_saguaro"), Vector2(606, 158), fg)
	if alpine:
		_add_sprite(Art.sprite("big_maple"), Vector2(598, 142), fg)
	if winter:
		_add_sprite(Art.sprite("big_snow_pine"), Vector2(602, 142), fg)
	if festive:
		_add_sprite(Art.sprite("snowman"), Vector2(604, 156), fg)
	fx_layer = Node2D.new()
	fg.add_child(fx_layer)
	var strip := "grass_desert" if desert else ("grass_alpine" if alpine else ("grass_winter" if winter or festive else "grass"))
	for x in range(0, W, 64):
		var g := _add_anim(strip, Vector2(x, 190))
		g.frame = (x / 64) % 2
		g.speed_scale = randf_range(0.8, 1.2)
		grass.append(g)
	weather = load("res://scripts/weather.gd").new()
	add_child(weather)  # in front of everything on the range, behind floating texts
	text_layer = Node2D.new()
	add_child(text_layer)
	hover_label = Art.label("", Art.GOLD)
	hover_label.visible = false
	text_layer.add_child(hover_label)


func _process(delta: float) -> void:
	_update_wind_visuals()
	if desert:
		_update_desert(delta)
	_update_weather(delta)
	var drift := 1.0 + Game.wind * 0.35  # clouds follow the wind (and can blow backwards)
	for i in clouds.size():
		var c := clouds[i]
		c.position.x += cloud_speed[i] * delta * drift
		if c.position.x < -c.texture.get_width() - 12:
			c.position.x = W + 10
		if c.position.x > W + 10:
			c.position.x = -c.texture.get_width() - 10
	if Game.max_range() != _shown_range or posts.size() != mini(Game.frontier + 2, Game.LANES.size()):
		_shown_range = Game.max_range()
		_rebuild_posts()
		if target:
			_place_target(true)
	if target and Game.target_hp > 0 and Game.distance != _shown_dist and not _moving:
		_move_target()
	# moving plate slides back and forth along its rail
	if target and view_type == "mover" and not _moving:
		_mover_t += delta * Game.time_scale
		var amp: float = RAIL_W[target_tier] / 2.0 - 4.0
		target.position.x = round(mover_base.x + sin(_mover_t * 1.7) * amp)
		_update_target_label()
	_update_posts()
	# screen shake (whole-pixel, decays fast)
	if not Prefs.shake:
		shake = 0.0
	if shake > 0.0:
		shake = maxf(0.0, shake - delta * 12.0)
		var a := int(round(shake))
		fg.position = Vector2(randi_range(-a, a), randi_range(-a, a)) if a > 0 else Vector2.ZERO
	else:
		fg.position = Vector2.ZERO


# ---------------------------------------------------------------- range geometry

func _update_wind_visuals() -> void:
	# hysteresis so the sock doesn't flicker between states near a threshold
	var w := absf(Game.wind)
	var lv := _sock_level
	if lv < 0:
		lv = Game.wind_level()
	elif lv == 0 and w > 3.6:
		lv = 1
	elif lv == 1 and w < 2.4:
		lv = 0
	elif lv == 1 and w > 9.6:
		lv = 2
	elif lv == 2 and w < 8.4:
		lv = 1
	var dir := -1.0 if Game.wind < -1.0 else (1.0 if Game.wind > 1.0 else _sock_dir)
	if lv != _sock_level or dir != _sock_dir:
		_sock_level = lv
		_sock_dir = dir
		var f := sock.frame
		sock.play("windsock_%d" % lv)
		sock.frame = f % 4
		sock.flip_h = dir < 0.0
		# keep the ring on the pole when mirrored
		sock.position = SOCK_ANCHOR - (Vector2(SOCK_W - 2, 2) if dir < 0.0 else Vector2(1, 2))
	sock.speed_scale = 0.8 + absf(Game.wind) / 10.0
	for g in grass:
		g.speed_scale = 0.6 + absf(Game.wind) / 5.0
	Sfx.set_wind(absf(Game.wind) / 15.0)


## Desert: warm dawn/dusk light, heat shimmer at midday, the odd tumbleweed in a breeze.
func _update_desert(delta: float) -> void:
	var sun := sin(PI * Game.day_t)
	var edge := Color(1.0, 0.8, 0.74) if Game.day_t < 0.5 else Color(1.0, 0.76, 0.66)
	tint.color = edge.lerp(Color(1.0, 0.99, 0.95), clampf(sun * 1.3, 0.0, 1.0))
	mirage_mat.set_shader_parameter("strength", Game.heat() * 0.9)
	_tumble_cd -= delta
	if _tumble_cd <= 0.0 and absf(Game.wind) > 3.0:
		_tumble_cd = randf_range(9.0, 22.0)
		_roll_tumbleweed()


## Spring showers, autumn leaves + rain, winter snow + squalls. Rain is purely atmosphere;
## winter squalls are the act's twist (Game.squall()).
func _update_weather(delta: float) -> void:
	var target_rain := 0.0
	Game.raining = _raining  # rivals care (Henrik hates the rain)
	match weather_kind:
		"showers", "autumn":
			_shower_t -= delta
			if _shower_t <= 0.0:
				_raining = not _raining
				_shower_t = randf_range(25.0, 50.0) if _raining else randf_range(50.0, 110.0)
			target_rain = (0.55 if weather_kind == "showers" else 0.7) if _raining else 0.0
			weather.leaves = 1.0 if weather_kind == "autumn" else 0.0
		"snow":
			weather.snow = 0.25 + 0.75 * Game.squall()
			fog.color.a = Game.squall() * 0.45
		"flurries":
			weather.snow = 0.3
	weather.rain = move_toward(weather.rain, target_rain, delta / 5.0)
	Sfx.set_rain(weather.rain)
	if tint and not desert:
		var grey := Color(0.82, 0.86, 0.94)
		if winter:
			grey = Color(0.9, 0.92, 1.0)
		var k: float = weather.rain if not winter else Game.squall() * 0.6
		tint.color = Color.WHITE.lerp(grey, k)
		if festive:
			tint.color = Color(0.86, 0.85, 1.0)  # village dusk


func _roll_tumbleweed() -> void:
	var dir := signf(Game.wind)
	var y := randf_range(176, 192)
	var tw_node := _add_anim("tumbleweed", Vector2(-14 if dir > 0 else W + 2, y), fg)
	tw_node.speed_scale = dir
	var dur := 900.0 / (40.0 + absf(Game.wind) * 9.0)
	var x0 := tw_node.position.x
	var x1 := W + 4.0 if dir > 0 else -16.0
	var tw := create_tween()
	tw.tween_method(func(k: float):
		tw_node.position = Vector2(round(lerpf(x0, x1, k)), round(y - absf(sin(k * 26.0)) * 4.0)), 0.0, 1.0, dur)
	tw.tween_callback(tw_node.queue_free)


## Alpine Ridge: uphill lanes sit up on a rock ledge, downhill ones a little lower.
## Scaled by size tier so far targets lift less (perspective).
func _lift(d: float) -> int:
	var a := Game.slope_of(d)
	if a == 0:
		return 0
	var k: float = [1.0, 0.8, 0.6, 0.45][tier_for(d)]
	return int(round(a * 0.9 * k)) if a > 0 else -int(round(-a * 0.3 * k))


## Screen-space progress along the field (compressed so near lanes don't bunch up).
func _field_t(d: float) -> float:
	return pow(clampf(d / Game.max_range(), 0.0, 1.0), 0.65)


func ground_pos(d: float) -> Vector2:
	var t := _field_t(d)
	return Vector2(round(lerpf(200.0, 598.0, t)), round(lerpf(184.0, 125.0, pow(t, 0.85))))


func tier_for(d: float) -> int:
	var t := _field_t(d)
	if t < 0.3:
		return 0
	if t < 0.55:
		return 1
	if t < 0.8:
		return 2
	return 3


func _rebuild_posts() -> void:
	for c in post_layer.get_children():
		c.queue_free()
	posts.clear()
	var last := mini(Game.frontier + 1, Game.LANES.size() - 1)
	for i in last + 1:
		var p := ground_pos(Game.LANES[i]) + Vector2(-20 if i < 4 else -24, 0)
		var s := _add_sprite(Art.sprite("distance_post"), p - Vector2(3, 10), post_layer)
		posts.append(s)
		if i > Game.frontier:
			s.modulate = Color(0.45, 0.45, 0.6)
			var lock := _add_sprite(Art.icon("lock"), Vector2(-2, -11), s)
			lock.scale = Vector2.ONE


func _post_at(mouse: Vector2) -> int:
	var best := -1
	var best_d := 9.0
	for i in posts.size():
		var c := posts[i].position + Vector2(3, 4)
		var dd := absf(mouse.x - c.x) + absf(mouse.y - c.y) * 0.6
		if dd < best_d:
			best_d = dd
			best = i
	return best


func _update_posts() -> void:
	var mouse := get_local_mouse_position()
	hovered = _post_at(mouse) if mouse.y < 200 else -1
	for i in posts.size():
		var p := posts[i]
		# hide a sign the target is standing in front of (except the current lane's own sign)
		# (compare against the target's ground point, not its raised ledge position)
		p.visible = target == null or i == Game.lane or absf(p.position.x + 3 - target.position.x) > 12 \
			or p.position.y + 10 > ground_pos(Game.distance).y + 2
		var base := Color(0.45, 0.45, 0.6) if i > Game.frontier else Color.WHITE
		if i == Game.lane:
			base = Color(1.25, 1.15, 0.7)
		p.modulate = base * (Color(1.3, 1.3, 1.3) if i == hovered else Color.WHITE)
	if hovered >= 0:
		var d: int = Game.LANES[hovered]
		hover_label.text = ("%dm" % d) if hovered <= Game.frontier else ("%dm - locked" % d)
		hover_label.add_theme_color_override("font_color", Art.GOLD if hovered <= Game.frontier else Art.MUTED)
		var w := hover_label.get_minimum_size().x
		hover_label.position = Vector2(clampf(round(posts[hovered].position.x + 3 - w / 2.0), 2, W - w - 2), posts[hovered].position.y - 22)
		hover_label.visible = true
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if hovered <= Game.frontier else Input.CURSOR_FORBIDDEN)
	else:
		hover_label.visible = false
		Input.set_default_cursor_shape(Input.CURSOR_ARROW)


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and hovered >= 0:
		if hovered <= Game.frontier:
			if hovered != Game.lane:
				Game.set_lane(hovered)
				Sfx.play("click", 0.1)
		else:
			Sfx.play("miss", 0.0, -6.0)
			var msg := "Land %d more hits at %dm" % [Game.clears_needed() - Game.frontier_clears, Game.LANES[Game.frontier]]
			if Game.at_act_cap():
				msg = "Win the %s first" % Game.act_final().name
			float_text(msg,
				posts[hovered].position + Vector2(3, -24), Art.MUTED)
		get_viewport().set_input_as_handled()


# ---------------------------------------------------------------- targets

## Aim point inside the target texture (texture's top-left = 0,0).
func _face_center_local() -> Vector2:
	var r: int = TIER_RADII[target_tier]
	match view_type:
		"steel":
			return Vector2((2 * r + 8) / 2.0, 5 + r)
		"mover":
			return Vector2((2 * r + 4) / 2.0, 1.5 + r)
		"clay", "ornament":
			if not clays.is_empty():
				var c: Sprite2D = clays[-1]
				return c.position - target.offset + c.texture.get_size() / 2.0
			return Vector2(target.texture.get_width() / 2.0, 0)
	var side := 2 * r + 4
	return Vector2(1 + side / 2.0, 1 + side / 2.0)


## Aim point relative to the target node's position (its ground point).
func _aim_local() -> Vector2:
	return target.offset + _face_center_local()


func face_center() -> Vector2:
	return target.position + _aim_local()


func _target_tex(tier: int) -> Texture2D:
	match view_type:
		"steel":
			return Art.sprite("steel_%d" % tier)
		"clay":
			return Art.sprite("rack_%d" % tier)
		"ornament":
			return Art.sprite("garland_%d" % tier)
		"gift":
			return Art.sprite("gift_%d_%d" % [tier, gift_col])
		"mover":
			return Art.sprite("mover_%d" % tier)
	return Art.sprite("paper_%d" % tier)


func _spawn_target(animate := true) -> void:
	if target:
		target.queue_free()
	if target_label:
		target_label.queue_free()
		target_label = null
	if rail:
		rail.queue_free()
		rail = null
	view_type = Game.current_type
	gift_col = randi() % 3
	if view_type == "mover":
		rail = Sprite2D.new()
		rail.centered = false
		target_layer.add_child(rail)
	if alpine and pedestal == null:
		pedestal = Sprite2D.new()
		pedestal.centered = false
		pedestal.region_enabled = true
		target_layer.add_child(pedestal)
	target = Sprite2D.new()
	target.centered = false
	if desert:
		target.material = mirage_mat  # far targets wobble in the midday heat
	target_layer.add_child(target)
	target_tier = -1
	_place_target(false)
	target_label = Art.label("", Art.PAPER)
	text_layer.add_child(target_label)
	_update_target_label()
	if animate:
		target.scale = Vector2(1, 0)
		var tw := create_tween()
		tw.tween_property(target, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		Sfx.play("target_up")
		_spawn_fx("dust", ground_pos(Game.distance) + Vector2(-6, -9))


func _place_target(_moving: bool) -> void:
	_shown_dist = Game.distance
	var tier := tier_for(Game.distance)
	if tier != target_tier:
		target_tier = tier
		target.texture = _target_tex(tier)
		for h in target.get_children():
			h.queue_free()
		clays.clear()
		var sz := target.texture.get_size()
		target.offset = Vector2(-floor(sz.x / 2.0), -sz.y)
		if view_type == "clay" or view_type == "ornament":
			# one clay (or bauble) per remaining hit, sitting on the plank
			var slot: int = CLAY_W[tier] + 1
			for k in maxi(0, Game.target_hp):
				var ct := Art.sprite("clay_%d" % tier) if view_type == "clay" else Art.sprite("bauble_%d_%d" % [tier, k % 3])
				var c := _add_sprite(ct, target.offset + Vector2(1 + k * slot, -ct.get_height() + 2), target)
				clays.append(c)
		if view_type == "mover":
			rail.texture = Art.sprite("rail_%d" % tier)
	var lift := _lift(Game.distance)
	var base := ground_pos(Game.distance) - Vector2(0, lift)
	mover_base = base
	target.position = base + (Vector2(0, -2) if view_type == "mover" else Vector2.ZERO)
	if rail:
		rail.position = base - Vector2(floor(rail.texture.get_width() / 2.0), 5)
	if pedestal:
		# rock outcrop from the ledge down to the field, for uphill lanes
		pedestal.visible = lift > 0
		if lift > 0:
			pedestal.texture = Art.sprite("rock_column_%d" % target_tier)
			var pw := pedestal.texture.get_width()
			pedestal.region_rect = Rect2(0, 0, pw, lift + 2)
			pedestal.position = Vector2(round(base.x - pw / 2.0), base.y - 1)
	_update_target_label()


func _update_target_label() -> void:
	if target_label == null or target == null:
		return
	target_label.text = "%dm" % int(Game.distance)
	var top := target.position + target.offset
	target_label.position = Vector2(round(target.position.x - target_label.get_minimum_size().x / 2.0), top.y - 12)


func _on_target_ready() -> void:
	_spawn_target(true)


## Range hand pulls the target down and pops it up at the new lane.
func _move_target() -> void:
	_moving = true
	var t := target
	var tw := create_tween()
	tw.tween_property(t, "scale", Vector2(1, 0), 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(func():
		if t != target:
			return
		_place_target(true)
		_spawn_fx("dust", target.position + Vector2(-6, -9))
		Sfx.play("target_up", 0.05, -4.0))
	tw.tween_property(t, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func(): _moving = false)


func _on_lane_unlocked(i: int) -> void:
	_rebuild_posts()
	Sfx.play("levelup", 0.0, 0.0)
	shake = 2.0
	var p := posts[i]
	p.scale = Vector2(1, 0)
	var tw := create_tween()
	tw.tween_interval(0.3)
	tw.tween_property(p, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	banner("NEW RECORD  %dm!" % Game.LANES[i], Art.GOLD)


func _on_streak_broken(n: int) -> void:
	float_text("streak lost (%d)" % n, Vector2(60, 140), Art.RED)


## Hired staff show up at the firing point.
func _update_staff() -> void:
	for pair in [[spotter, "spotter"], [coach, "coach"]]:
		var n: AnimatedSprite2D = pair[0]
		var hired := Game.lvl(pair[1]) > 0
		if hired and not n.visible:
			n.visible = true
			_spawn_fx("dust", n.position + Vector2(2, 6))
		n.visible = hired


## Shooter packs up and leaves for an event (or comes back).
func _set_away(on: bool, animate := true) -> void:
	var tw := create_tween()
	if on:
		away_sign.visible = true
		away_sign.modulate.a = 0.0
		tw.tween_property(shooter, "modulate:a", 0.0, 0.3 if animate else 0.0)
		tw.parallel().tween_property(away_sign, "modulate:a", 1.0, 0.3 if animate else 0.0)
		if animate:
			_spawn_fx("dust", SHOOTER_POS + Vector2(30, 14))
			Sfx.play("target_up", 0.1, -4.0)
	else:
		tw.tween_property(away_sign, "modulate:a", 0.0, 0.25)
		tw.tween_callback(func(): away_sign.visible = false)
		tw.parallel().tween_property(shooter, "modulate:a", 1.0, 0.3)
		_spawn_fx("dust", SHOOTER_POS + Vector2(30, 14))


func _on_event_finished(res: Dictionary) -> void:
	_set_away(false)
	if res.place == 1:
		confetti(60)


## Celebration: coloured paper scraps rain over the range.
func confetti(n: int) -> void:
	var cols := [Art.GOLD, Art.RED, Art.SKY, Art.MONEY, Art.PAPER]
	for i in n:
		var bit := ColorRect.new()
		bit.color = cols[i % cols.size()]
		bit.size = Vector2(2, 1) if randf() < 0.5 else Vector2(1, 2)
		var start := Vector2(randf_range(0, W), randf_range(-40, -4))
		bit.position = start
		text_layer.add_child(bit)
		var fall := randf_range(1.6, 3.0)
		var sway := randf_range(6, 16)
		var ph := randf() * TAU
		var tw := create_tween()
		tw.tween_method(func(k: float):
			bit.position = Vector2(round(start.x + sin(k * 9.0 + ph) * sway), round(start.y + k * 230.0)), 0.0, 1.0, fall)
		tw.tween_callback(bit.queue_free)


## Big centred announcement that pops in, holds, and fades.
func banner(t: String, color: Color) -> void:
	var l := Art.label(t, color, 22)
	text_layer.add_child(l)
	var sz := l.get_minimum_size()
	l.position = Vector2(round(W / 2.0 - sz.x / 2.0), 52)
	l.pivot_offset = sz / 2.0
	l.scale = Vector2(0.2, 0.2)
	var tw := create_tween()
	tw.tween_property(l, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(1.4)
	tw.tween_property(l, "modulate:a", 0.0, 0.4)
	tw.tween_callback(l.queue_free)


func _knock_down() -> void:
	if target == null:
		return
	var t := target
	var burst_at := face_center()
	target = null
	clays.clear()
	if rail:
		var rl := rail
		rail = null
		create_tween().tween_property(rl, "modulate:a", 0.0, 0.5).finished.connect(rl.queue_free)
	if target_label:
		target_label.queue_free()
		target_label = null
	Game.busy += 1
	Sfx.play("target_fall")
	if view_type == "paper":
		_paper_burst(burst_at, 10)
	var tw := create_tween()
	tw.tween_property(t, "rotation", deg_to_rad(80), 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(func():
		_spawn_fx("dust", t.position + Vector2(4, -10))
		shake = maxf(shake, 1.0))
	tw.tween_property(t, "modulate:a", 0.0, 0.25)
	tw.tween_callback(func():
		t.queue_free()
		Game.busy -= 1)


# ---------------------------------------------------------------- shooting

func _on_shot(r: Dictionary) -> void:
	shooter.play("shooter_fire")
	Sfx.play("shot", 0.08)
	_spawn_fx("muzzle_flash", MUZZLE + Vector2(0, -4))
	var sm := _spawn_fx("smoke", MUZZLE + Vector2(-2, -12))
	var tw := create_tween()
	tw.tween_property(sm, "position", sm.position + Vector2(randf_range(4, 10), -6), 0.6)
	shake = 2.0
	if target == null:
		return
	var impact: Vector2
	var r_px: float = TIER_RADII[target_tier]
	var local := Vector2.ZERO  # hit point relative to the target (it may be moving)
	if r.hit:
		var spread := r_px * (0.25 if r.bullseye else 0.85)
		if view_type == "clay" or view_type == "ornament":
			spread = 1.0
		var ang := randf() * TAU
		var rad := sqrt(randf()) * spread
		if not r.bullseye and view_type != "clay" and view_type != "ornament":
			rad = maxf(rad, r_px * 0.3)
		local = (_aim_local() + Vector2(cos(ang), sin(ang)) * rad).round()
		impact = target.position + local
	else:
		# kicks up dirt beside/behind the target
		# in a crosswind, misses mostly land downwind
		var side := -1.0 if randf() < 0.5 else 1.0
		if absf(r.wind) > 2.0 and randf() < 0.8:
			side = signf(r.wind)
		impact = target.position + Vector2(side * randf_range(r_px + 3, r_px + 14), randf_range(-2, 1))
	impact = impact.round()
	var flight := clampf(r.distance / 900.0, 0.07, 0.6)
	# the bullet's path bows with the wind (more over long distances)
	var bow := clampf(r.wind * 0.9 * (r.distance / 500.0), -26.0, 26.0)
	_tracer(MUZZLE, impact, flight, bow, r.get("ammo", ""))
	get_tree().create_timer(flight).timeout.connect(_impact.bind(r, impact, local))


func _on_shooter_anim_done() -> void:
	match shooter.animation:
		"shooter_fire":
			shooter.play("shooter_bolt")
			Sfx.play("bolt", 0.05, -6.0)
			_eject_casing()
		"shooter_bolt":
			shooter.play("shooter_idle")


func _impact(r: Dictionary, p: Vector2, local: Vector2) -> void:
	if r.hit and target:
		p = target.position + local  # follow a moving target
		match view_type:
			"steel", "mover":
				# lead splash + ring; smaller plates ring higher
				Sfx.play("ding", 0.04, -3.0)
				Sfx.pitch_last(1.0 + target_tier * 0.18)
				_add_sprite(Art.sprite("splash"), local - Vector2(1, 1), target)
				_rock(target)
				_flash(target)
			"clay", "ornament":
				Sfx.play("shatter", 0.08)
				if view_type == "ornament":
					Sfx.pitch_last(1.35)  # thin glass rather than clay
				if not clays.is_empty():
					var c: Sprite2D = clays.pop_back()
					var at := target.position + c.position + c.texture.get_size() / 2.0
					c.queue_free()
					if view_type == "ornament":
						_paper_burst(at, 10, [Color("#ffe27a"), Color("#ffffff"), Color("#f0604a"), Color("#8cc2f2")])
					else:
						_paper_burst(at, 8, [Color("#ffa458"), Color("#e8703a"), Color("#a8402a")])
			_:
				Sfx.play("hit_paper")
				# children ignore Sprite2D.offset, so this is relative to the target's ground point
				_add_sprite(Art.sprite("hole"), local - Vector2(1, 1), target)
				_wobble(target)
				_paper_burst(p, 3)
		if r.bullseye:
			_spawn_fx("sparkle", p - Vector2(3, 3))
			Sfx.play("bullseye", 0.02)
			float_text("BULLSEYE!", p + Vector2(0, -22), Art.GOLD)
		Sfx.play("cash", 0.04, -4.0)
		float_text("+$" + Game.fmt(r.cash), p + Vector2(0, -12), Art.MONEY)
		if r.get("present", false):
			float_text("+1 PRESENT", p + Vector2(0, -30), Art.GOLD)
			_spawn_fx("sparkle", p - Vector2(3, 10))
			Sfx.play("bullseye", 0.0, -6.0)
			Sfx.pitch_last(1.5)
		var s: int = r.get("streak", 0)
		if s >= 5 and s % 5 == 0:
			float_text("STREAK %d  x%.1f" % [s, r.mult], Vector2(70, 140), Art.GOLD)
			Sfx.play("bullseye", 0.0, -8.0)
		if r.broken:
			get_tree().create_timer(0.12).timeout.connect(_knock_down)
	else:
		Sfx.play("miss")
		_spawn_fx("dust", p - Vector2(6, 9))
		float_text("miss", p + Vector2(0, -10), Art.MUTED)


# ---------------------------------------------------------------- effects

func _spawn_fx(anim: String, pos: Vector2) -> AnimatedSprite2D:
	var a := _add_anim(anim, pos.round(), fx_layer)
	a.animation_finished.connect(a.queue_free)
	return a


func _tracer(from: Vector2, to: Vector2, t: float, bow := 0.0, ammo := "") -> void:
	var line := Line2D.new()
	line.width = 2.0 if ammo == "tracer" or ammo == "heavy" else 1.0
	line.default_color = Game.AMMO_COLOR.get(ammo, Game.AMMO_COLOR[""])
	line.antialiased = false
	line.points = PackedVector2Array([from, from])
	fx_layer.add_child(line)
	# quadratic curve: control point pushed sideways (upwind) so the shot drifts onto target
	var ctrl := (from + to) / 2.0 + Vector2(-bow, -absf(bow) * 0.2 - from.distance_to(to) * 0.04)
	var path := func(k: float) -> Vector2:
		var a := from.lerp(ctrl, k)
		var b := ctrl.lerp(to, k)
		return a.lerp(b, k)
	var tail_k := clampf(28.0 / maxf(1.0, from.distance_to(to)), 0.05, 0.35)
	var tw := create_tween()
	tw.tween_method(func(k: float):
		var pts := PackedVector2Array()
		var k0 := maxf(0.0, k - tail_k)
		for i in 5:
			pts.append((path.call(lerpf(k0, k, i / 4.0)) as Vector2).round())
		line.points = pts, 0.0, 1.0, t)
	tw.tween_callback(line.queue_free)


func _eject_casing() -> void:
	var c := _add_anim("casing", EJECT, fx_layer)
	c.speed_scale = randf_range(0.8, 1.3)
	var start := EJECT
	var land := Vector2(EJECT.x - randf_range(8, 18), 184 + randf_range(-1, 1))
	var peak := randf_range(14, 22)
	var tw := create_tween()
	tw.tween_method(func(k: float):
		var x := lerpf(start.x, land.x, k)
		var y := lerpf(start.y, land.y, k) - sin(k * PI) * peak
		c.position = Vector2(round(x), round(y)), 0.0, 1.0, 0.45)
	# little bounce then rest
	tw.tween_property(c, "position", land + Vector2(-3, -3), 0.1)
	tw.tween_property(c, "position", land + Vector2(-5, 0), 0.1)
	tw.tween_callback(c.stop)
	tw.tween_interval(1.5)
	tw.tween_property(c, "modulate:a", 0.0, 0.5)
	tw.tween_callback(c.queue_free)


func _wobble(node: Node2D) -> void:
	var base_x := node.position.x
	var tw := create_tween()
	tw.tween_property(node, "position:x", base_x + 1, 0.04)
	tw.tween_property(node, "position:x", base_x - 1, 0.06)
	tw.tween_property(node, "position:x", base_x, 0.05)


## Gentle rock for hanging/standing steel (rotates around its base).
func _rock(node: Node2D) -> void:
	var tw := create_tween()
	tw.tween_property(node, "rotation", 0.07, 0.05)
	tw.tween_property(node, "rotation", -0.05, 0.1)
	tw.tween_property(node, "rotation", 0.02, 0.08)
	tw.tween_property(node, "rotation", 0.0, 0.08)


## Quick white flash on impact.
func _flash(node: CanvasItem) -> void:
	var tw := create_tween()
	tw.tween_property(node, "modulate", Color(1.8, 1.8, 1.8), 0.03)
	tw.tween_property(node, "modulate", Color.WHITE, 0.12)


func _paper_burst(at: Vector2, n: int, colors: Array = []) -> void:
	for i in n:
		var bit := ColorRect.new()
		if colors.is_empty():
			bit.color = Art.PAPER if randf() < 0.7 else Color("#bdae8f")
		else:
			bit.color = colors[i % colors.size()]
		bit.size = Vector2(1, 1) if randf() < 0.6 else Vector2(2, 1)
		bit.position = at
		fx_layer.add_child(bit)
		var v := Vector2(randf_range(-18, 18), randf_range(-26, -8))
		var dur := randf_range(0.4, 0.8)
		var tw := create_tween()
		tw.tween_method(func(k: float):
			bit.position = (at + v * k * dur * 2.0 + Vector2(0, 60) * pow(k * dur, 2)).round(), 0.0, 1.0, dur)
		tw.parallel().tween_property(bit, "modulate:a", 0.0, dur).set_delay(dur * 0.5)
		tw.tween_callback(bit.queue_free)


func float_text(t: String, at: Vector2, color: Color) -> void:
	var l := Art.label(t, color)
	text_layer.add_child(l)
	var w := l.get_minimum_size().x
	l.position = Vector2(round(at.x - w / 2.0), round(at.y))
	l.position.x = clampf(l.position.x, 2, W - w - 2)
	var tw := create_tween()
	tw.tween_property(l, "position:y", l.position.y - 14, 0.9).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.35).set_delay(0.55)
	tw.tween_callback(l.queue_free)
