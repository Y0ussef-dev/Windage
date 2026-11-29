extends CanvasLayer
## Front-end on top of everything: title screen, settings window, first-time tips.

const VERSION := "v0.8"

## First-time tips. Each is shown once, when its condition first becomes true.
const TIPS := [
	{"id": "setup", "text": "Hold SPACE (or the SET UP TARGET button) to put up a target. Your shooter fires on their own!", "pos": Vector2(206, 262)},
	{"id": "lanes", "text": "New lane! Click the distance signs on the range, or use < > (A / D) to switch. Farther pays more but you hit less.", "pos": Vector2(206, 54)},
	{"id": "streak", "text": "Hits in a row build a STREAK multiplier (up to x3). One miss resets it, so closer lanes keep streaks alive.", "pos": Vector2(206, 54)},
	{"id": "events", "text": "Events are open! Compete in the EVENTS tab for cash and reputation. Your shooter leaves the range while competing.", "pos": Vector2(424, 140)},
	{"id": "cap", "text": "Your record is capped for this act. Win the act's final event (trophy icon) to go further.", "pos": Vector2(424, 140)},
	{"id": "wind", "text": "Wind hurts long shots. Watch the windsock and the Wind readout, and push records in the calm spells.", "pos": Vector2(206, 54)},
	{"id": "mirage", "text": "Heat mirage! Midday air makes long shots wander. Watch the Time and Heat readouts, and push your record at dawn and dusk.", "pos": Vector2(206, 54)},
	{"id": "slope", "text": "Alpine Ridge: every lane has a slope. Steep lanes are harder to hit, but the thin air pays extra. Check the Slope readout, and the Angle Indicator in the shop.", "pos": Vector2(206, 54)},
	{"id": "squall", "text": "Winter at Frostline: snow squalls roll in and hide the far targets. Watch the Snow and Visibility readouts, and push long shots between squalls.", "pos": Vector2(206, 54)},
	{"id": "trophies", "text": "Achievements unlock cosmetics. Check TROPHIES and the LOCKER (top right).", "pos": Vector2(424, 26)},
	{"id": "holiday", "text": "Happy holidays! The Holiday Village is open until Jan 6. TRAVEL there to shoot gift boxes for Presents, enter the Holiday Cup, and spend Presents on festive gear (GIFTS).", "pos": Vector2(424, 26)},
]

var main: Node
var root: Control
var title: Control
var settings_win: PanelContainer
var confirm_win: PanelContainer
var tip_panel: PanelContainer
var tips_enabled := true
var _tip_timer := 0.0


func _ready() -> void:
	layer = 5
	root = Control.new()
	root.theme = UITheme.build()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)


func _label(t: String, variation := "", size := 11) -> Label:
	var l := Label.new()
	l.text = t
	l.theme_type_variation = variation
	if size != 11:
		l.add_theme_font_size_override("font_size", size)
	return l


func _button(t: String, cb: Callable, w := 120) -> Button:
	var b := Button.new()
	b.text = t
	b.custom_minimum_size = Vector2(w, 17)
	b.pressed.connect(func():
		Sfx.play("click", 0.05)
		cb.call())
	return b


# ---------------------------------------------------------------- title

func show_title() -> void:
	close_settings()
	Game.paused = true
	Game.save_game()
	main.ui.visible = false
	title = Control.new()
	title.set_anchors_preset(Control.PRESET_FULL_RECT)
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(title)
	var floor_bg := ColorRect.new()
	floor_bg.color = Color("#191426")
	floor_bg.position = Vector2(0, 200)
	floor_bg.size = Vector2(640, 160)
	title.add_child(floor_bg)
	# logo at 2x, gently bobbing
	var tex := Art.ui("logo")
	var logo := TextureRect.new()
	logo.texture = tex
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_SCALE
	logo.size = tex.get_size() * 2
	logo.position = Vector2(round(320 - tex.get_width()), 30)
	title.add_child(logo)
	# owned by the logo, so the endless loop dies with it (a looping tween on a freed
	# target finishes instantly forever = hard freeze in release builds)
	var bob := logo.create_tween().set_loops()
	bob.tween_property(logo, "position:y", 33.0, 1.6).set_trans(Tween.TRANS_SINE)
	bob.tween_property(logo, "position:y", 30.0, 1.6).set_trans(Tween.TRANS_SINE)
	var plate := PanelContainer.new()
	plate.theme_type_variation = "Inset"
	title.add_child(plate)
	plate.add_child(_label("Read the wind.  Push the record.", "Gold"))
	plate.reset_size()
	plate.position = Vector2(round(320 - plate.get_combined_minimum_size().x / 2.0), 112)
	# menu
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 4)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	title.add_child(col)
	if Game.has_progress():
		col.add_child(_button("CONTINUE", func(): start_game()))
	col.add_child(_button("NEW GAME", func(): new_game()))
	col.add_child(_button("SETTINGS", func(): open_settings()))
	if not OS.has_feature("web"):  # a browser tab can't quit itself
		col.add_child(_button("QUIT", func(): get_tree().quit()))
	col.reset_size()
	col.position = Vector2(round(320 - col.get_combined_minimum_size().x / 2.0), 222)
	var foot := _label("%s   -   F11 fullscreen   -   ESC settings" % VERSION, "Muted")
	foot.position = Vector2(6, 346)
	title.add_child(foot)
	if Game.has_progress():
		var stats := _label("Act %d: %s at %s  -  Record %dm  -  %s played" % [Game.act, Game.venue().season, Game.venue().name, Game.LANES[Game.frontier], Game.fmt_time(Game.play_time)], "Muted")
		stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		stats.position = Vector2(0, 204)
		stats.size = Vector2(640, 12)
		title.add_child(stats)
	Sfx.play_music(Game.venue().music)


func new_game() -> void:
	if Game.has_progress():
		confirm("Start a new game?\nAll progress and achievements will be lost.", func():
			Game.reset_all()
			get_tree().reload_current_scene())
	else:
		start_game()


func start_game() -> void:
	if title == null:
		return
	var t := title
	title = null
	var tw := create_tween()
	tw.tween_property(t, "modulate:a", 0.0, 0.3)
	tw.tween_callback(t.queue_free)
	main.ui.visible = true
	Game.paused = false


func confirm(text: String, yes: Callable) -> void:
	if confirm_win:
		confirm_win.queue_free()
	confirm_win = PanelContainer.new()
	root.add_child(confirm_win)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	confirm_win.add_child(v)
	var l := _label(text)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(l)
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 8)
	v.add_child(h)
	h.add_child(_button("YES", func():
		confirm_win.queue_free()
		confirm_win = null
		yes.call(), 60))
	h.add_child(_button("NO", func():
		confirm_win.queue_free()
		confirm_win = null, 60))
	confirm_win.reset_size()
	confirm_win.position = (Vector2(640, 360) - confirm_win.get_combined_minimum_size()) / 2.0


# ---------------------------------------------------------------- settings

func settings_open() -> bool:
	return settings_win != null


func open_settings() -> void:
	close_settings()
	settings_win = PanelContainer.new()
	settings_win.custom_minimum_size = Vector2(250, 0)
	root.add_child(settings_win)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	settings_win.add_child(v)
	var top := HBoxContainer.new()
	v.add_child(top)
	var t := _label("SETTINGS", "Gold")
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(t)
	var x := Button.new()
	x.text = "X"
	x.theme_type_variation = "Tab"
	x.custom_minimum_size = Vector2(15, 14)
	x.pressed.connect(close_settings)
	top.add_child(x)
	for row in [["Master volume", "master"], ["Music", "music"], ["Sound effects", "sfx"]]:
		var h := HBoxContainer.new()
		v.add_child(h)
		var l := _label(row[0], "Muted")
		l.custom_minimum_size = Vector2(96, 0)
		h.add_child(l)
		var s := HSlider.new()
		s.min_value = 0.0
		s.max_value = 1.0
		s.step = 0.05
		s.value = Prefs.get(row[1])
		s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		s.custom_minimum_size = Vector2(0, 10)
		var key: String = row[1]
		s.value_changed.connect(func(val):
			Prefs.set(key, val)
			Prefs.apply()
			Prefs.save()
			if key == "sfx":
				Sfx.play("click"))
		h.add_child(s)
	for row in [["Fullscreen (F11)", "fullscreen"], ["Screen shake", "shake"]]:
		var h := HBoxContainer.new()
		v.add_child(h)
		var l := _label(row[0], "Muted")
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(l)
		var b := Button.new()
		b.theme_type_variation = "Tab"
		b.custom_minimum_size = Vector2(44, 14)
		var key: String = row[1]
		b.text = "ON" if Prefs.get(key) else "OFF"
		b.pressed.connect(func():
			Prefs.set(key, not Prefs.get(key))
			Prefs.apply()
			Prefs.save()
			b.text = "ON" if Prefs.get(key) else "OFF"
			Sfx.play("click"))
		h.add_child(b)
	var btns := HBoxContainer.new()
	btns.alignment = BoxContainer.ALIGNMENT_CENTER
	btns.add_theme_constant_override("separation", 4)
	v.add_child(btns)
	if title == null:
		btns.add_child(_button("TITLE SCREEN", func(): show_title(), 84))
	if not OS.has_feature("web"):
		btns.add_child(_button("QUIT GAME", func():
			Game.save_game()
			get_tree().quit(), 76))
	settings_win.reset_size()
	settings_win.position = (Vector2(640, 360) - settings_win.get_combined_minimum_size()) / 2.0 - Vector2(0, 40)
	settings_win.position = settings_win.position.round()


func close_settings() -> void:
	if settings_win:
		settings_win.queue_free()
		settings_win = null


# ---------------------------------------------------------------- tips

func _process(delta: float) -> void:
	if not tips_enabled or title != null or Game.paused:
		return
	if tip_panel and tip_panel.get_meta("id", "") == "setup" and Game.target_hp > 0:
		_dismiss_tip()
	_tip_timer += delta
	if _tip_timer < 0.5 or tip_panel != null:
		return
	_tip_timer = 0.0
	for t in TIPS:
		if Game.tips_seen.has(t.id):
			continue
		if _tip_due(t.id):
			_show_tip(t)
			return


func _tip_due(id: String) -> bool:
	match id:
		"setup":
			return Game.target_hp <= 0 and Game.shots == 0
		"lanes":
			return Game.frontier >= 1
		"streak":
			return Game.streak >= 5
		"events":
			for ev in Game.EVENTS:
				if Game.can_enter(ev):
					return true
			return false
		"cap":
			return Game.at_act_cap()
		"wind":
			return Game.wind_on() and absf(Game.wind) > 3.0
		"trophies":
			return Game.achieved.size() >= 2
		"mirage":
			return Game.is_twist("mirage") and Game.heat() > 0.3 and Game.frontier >= 3
		"slope":
			return Game.is_twist("slope") and Game.frontier >= 2
		"squall":
			return Game.is_twist("squall") and Game.squall() > 0.3
		"holiday":
			return Game.holiday_active() and Game.shots > 0
	return false


func _show_tip(t: Dictionary) -> void:
	tip_panel = PanelContainer.new()
	tip_panel.set_meta("id", t.id)
	tip_panel.custom_minimum_size = Vector2(210, 0)
	root.add_child(tip_panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	tip_panel.add_child(v)
	v.add_child(_label("TIP", "Gold"))
	var l := _label(t.text)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD
	l.custom_minimum_size = Vector2(200, 0)
	v.add_child(l)
	var ok := Button.new()
	ok.text = "GOT IT"
	ok.size_flags_horizontal = Control.SIZE_SHRINK_END
	ok.custom_minimum_size = Vector2(56, 15)
	ok.pressed.connect(_dismiss_tip)
	v.add_child(ok)
	tip_panel.reset_size()
	tip_panel.position = t.pos
	tip_panel.modulate.a = 0.0
	create_tween().tween_property(tip_panel, "modulate:a", 1.0, 0.25)
	Sfx.play("click", 0.0, -4.0)


func _dismiss_tip() -> void:
	if tip_panel == null:
		return
	Game.tips_seen[tip_panel.get_meta("id")] = true
	Game.save_game()
	var p := tip_panel
	tip_panel = null
	var tw := create_tween()
	tw.tween_property(p, "modulate:a", 0.0, 0.2)
	tw.tween_callback(p.queue_free)
