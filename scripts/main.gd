extends Node
## Builds the screen: range view on top, three pixel panels below, HUD + overlays.

const RangeView := preload("res://scripts/range_view.gd")

var range_view: Node2D
var ui: Control
# HUD
var cash_label: Label
var rep_label: Label
var streak_label: Label
var act_panel: PanelContainer
var act_label: Label
var ammo_panel: PanelContainer
var ammo_icon: TextureRect
var ammo_label: Label
# stats
var stat_rows := {}
var rec_acc: Label
var rec_bull: Label
var rec_streak: Label
var rec_best: Label
# range panel
var lane_prev: Button
var lane_next: Button
var lane_value: Label
var record_value: Label
var push_text: Label
var push_count: Label
var push_bar: ProgressBar
var info_hit: Label
var info_cash: Label
var info_rate: Label
var info_streak: Label
var info_wind: Label
var info_wind_pen: Label
var target_bar: ProgressBar
var target_text: Label
var type_btn: Button
var type_desc: Label
var setup_btn: Button
var setup_bar: ProgressBar
# right panel
var tab_btns := {}
var tab_pages := {}
var shop_rows := []
var event_rows := []
var ammo_rows := []
var ammo_header: Label
var ammo_locked_note: Label
# overlays
var away_panel: PanelContainer
var match_view: Control       ## the scope minigame while the player shoots an event
var away_title: Label
var away_bar: ProgressBar
var away_time: Label
var result_card: PanelContainer
var _result_queue := []
# meta screens
var trophy_btn: Button
var locker_btn: Button
var meta_box: HBoxContainer
var info_heat: Label
var info_time: Label
var twist_rows := {}
var window: PanelContainer
var _toast_queue := []
var _toast: PanelContainer
var _new_cosmetic := false
var _preview: Node2D
var _preview_note: Label
var _locker_btns := {}

var front: CanvasLayer
var travel_btn: Button
var gifts_btn: Button
var _built_venue := ""     ## the range this scene was built for
var _cli_args := {}
var _bot_running := false
var _shown_cash := 0.0
var _shown_streak := 0
var _bot_t := 0.0


func _ready() -> void:
	# dev: --act=N preview must be applied before the range builds its art
	if OS.is_debug_build() and not Game.skip_title:  # not again after travelling to a new range
		for a in OS.get_cmdline_user_args():
			if a.begins_with("--act="):
				Game.act = int(a.split("=")[1])
				Game.no_save = true  # a preview: never write the fake act into the real save
			elif a == "--holiday":
				Game.holiday_forced = true
			elif a.begins_with("--visit="):
				Game.visit = int(a.split("=")[1])
	range_view = RangeView.new()
	add_child(range_view)
	_built_venue = Game.venue_id()

	var layer := CanvasLayer.new()
	add_child(layer)
	ui = Control.new()
	ui.theme = UITheme.build()
	ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(ui)

	var floor_bg := ColorRect.new()
	floor_bg.color = Color("#191426")
	floor_bg.position = Vector2(0, 200)
	floor_bg.size = Vector2(640, 160)
	ui.add_child(floor_bg)

	_build_hud()
	_build_stats(Rect2(4, 203, 196, 154))
	_build_range_panel(Rect2(203, 203, 234, 154))
	_build_right(Rect2(440, 203, 196, 154))
	_build_away_overlay()
	_build_meta_buttons()
	Game.achievement_unlocked.connect(_on_achievement)

	Game.stat_leveled.connect(_on_stat_leveled)
	Game.event_finished.connect(_on_event_finished)
	Game.event_started.connect(_on_event_started)
	Game.act_changed.connect(func(_a): _update_act_label())
	Game.ammo_mastered.connect(func(id, l):
		range_view.float_text("%s mastery %d!" % [Game.ammo_def(id).name, l], Vector2(320, 70), Art.GOLD)
		Sfx.play("levelup", 0.0, -4.0))
	Game.game_won.connect(_show_victory)
	_shown_cash = Game.cash
	_update_act_label()
	_select_tab("shop")
	front = load("res://scripts/front.gd").new()
	front.main = self
	add_child(front)
	if Game.skip_title:
		# arrived at a new act's range: straight into play with a welcome
		# (dev command-line options were already applied before the trip, so skip them)
		Game.skip_title = false
		_arrive.call_deferred()
		return
	elif OS.get_cmdline_user_args().is_empty() or not OS.is_debug_build():
		front.show_title.call_deferred()
	else:
		front.tips_enabled = false  # dev / screenshot / bot runs skip the front-end
		Sfx.play_music(Game.venue().music)  # the title normally starts it; previews still want it
	_handle_cli()


# ---------------------------------------------------------------- small builders

func _panel(r: Rect2, title: String, icon := "") -> VBoxContainer:
	var p := PanelContainer.new()
	p.position = r.position
	p.size = r.size
	ui.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 3)
	p.add_child(v)
	if title != "":
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 3)
		if icon != "":
			h.add_child(_icon(icon))
		var t := Label.new()
		t.text = title
		t.theme_type_variation = "Gold"
		h.add_child(t)
		v.add_child(h)
	return v


func _icon(name: String) -> TextureRect:
	var r := TextureRect.new()
	r.texture = Art.icon(name)
	r.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	r.custom_minimum_size = Vector2(10, 10)
	return r


func _bar(variation := "") -> ProgressBar:
	var b := ProgressBar.new()
	b.show_percentage = false
	b.custom_minimum_size = Vector2(0, 6)
	b.max_value = 1.0
	b.step = 0.0
	if variation != "":
		b.theme_type_variation = variation
	return b


func _row(left: String, variation := "Muted") -> Array:
	var h := HBoxContainer.new()
	var a := Label.new()
	a.text = left
	a.theme_type_variation = variation
	a.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var b := Label.new()
	b.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	h.add_child(a)
	h.add_child(b)
	return [h, b]


func _label(t: String, variation := "") -> Label:
	var l := Label.new()
	l.text = t
	l.theme_type_variation = variation
	return l


## A label that wraps instead of widening its container (keeps the side panels on screen).
func _wrap_label(t: String, variation := "") -> Label:
	var l := _label(t, variation)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.custom_minimum_size = Vector2(1, 0)
	return l


func _small_btn(t: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = t
	b.theme_type_variation = "Tab"
	b.custom_minimum_size = Vector2(15, 14)
	b.pressed.connect(cb)
	return b


func _scroll_list(parent: Control) -> VBoxContainer:
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	parent.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 2)
	scroll.add_child(list)
	return list


# ---------------------------------------------------------------- HUD

func _build_hud() -> void:
	var p := PanelContainer.new()
	p.position = Vector2(4, 4)
	ui.add_child(p)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 4)
	p.add_child(h)
	h.add_child(_icon("cash"))
	cash_label = _label("", "Money")
	cash_label.custom_minimum_size = Vector2(46, 0)
	h.add_child(cash_label)
	h.add_child(_icon("rep"))
	rep_label = _label("", "Gold")
	rep_label.custom_minimum_size = Vector2(18, 0)
	h.add_child(rep_label)
	streak_label = _label("", "Gold")
	h.add_child(streak_label)

	act_panel = PanelContainer.new()
	ui.add_child(act_panel)
	act_label = _label("", "Gold")
	act_panel.add_child(act_label)

	ammo_panel = PanelContainer.new()
	ui.add_child(ammo_panel)
	var ah := HBoxContainer.new()
	ah.add_theme_constant_override("separation", 3)
	ammo_panel.add_child(ah)
	ammo_icon = _icon("ammo_match")
	ah.add_child(ammo_icon)
	ammo_label = _label("")
	ah.add_child(ammo_label)


func _update_act_label() -> void:
	if Game.at_holiday():
		act_label.text = "ACT %d  -  HOLIDAY VILLAGE" % Game.act
	elif Game.visiting():
		act_label.text = "ACT %d  -  VISITING %s" % [Game.act, Game.range_title()]
	else:
		act_label.text = "ACT %d  -  %s" % [Game.act, Game.act_name()]
	act_panel.reset_size()
	act_panel.position = Vector2(round(320 - act_panel.get_combined_minimum_size().x / 2.0), 4)
	if travel_btn:
		travel_btn.visible = Game.act >= 2 or Game.holiday_active()

# ---------------------------------------------------------------- stats panel

func _build_stats(r: Rect2) -> void:
	var v := _panel(r, "SHOOTER", "rep")
	v.add_theme_constant_override("separation", 2)
	for id in Game.STATS:
		var def: Dictionary = Game.STATS[id]
		var box := PanelContainer.new()
		box.theme_type_variation = "Inset"
		v.add_child(box)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 4)
		box.add_child(h)
		h.add_child(_icon(def.icon))
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 0)
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(col)
		var top := HBoxContainer.new()
		var name := _label(def.name)
		name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var lv := _label("", "Gold")
		top.add_child(name)
		top.add_child(lv)
		col.add_child(top)
		var bar := _bar("BarBlue")
		col.add_child(bar)
		stat_rows[id] = {"lvl": lv, "bar": bar, "box": box}
	var rec := GridContainer.new()
	rec.columns = 2
	rec.add_theme_constant_override("h_separation", 8)
	rec.add_theme_constant_override("v_separation", 0)
	v.add_child(rec)
	for pair in [["Accuracy", "rec_acc"], ["Bullseyes", "rec_bull"], ["Best streak", "rec_streak"], ["Best shot", "rec_best"]]:
		var row := _row(pair[0])
		row[0].custom_minimum_size = Vector2(88, 0)
		rec.add_child(row[0])
		set(pair[1], row[1])


# ---------------------------------------------------------------- range panel

func _build_range_panel(r: Rect2) -> void:
	var v := _panel(r, "RANGE", "target")
	var lr := HBoxContainer.new()
	lr.add_theme_constant_override("separation", 3)
	v.add_child(lr)
	lr.add_child(_label("Lane", "Muted"))
	lane_prev = _small_btn("<", func(): _step_lane(-1))
	lr.add_child(lane_prev)
	lane_value = _label("", "Gold")
	lane_value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lane_value.custom_minimum_size = Vector2(38, 0)
	lr.add_child(lane_value)
	lane_next = _small_btn(">", func(): _step_lane(1))
	lr.add_child(lane_next)
	record_value = Label.new()
	record_value.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	record_value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	lr.add_child(record_value)
	var pr := _row("", "Muted")
	v.add_child(pr[0])
	push_text = pr[0].get_child(0)
	push_count = pr[1]
	push_bar = _bar("BarYellow")
	v.add_child(push_bar)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 0)
	v.add_child(grid)
	for pair in [["Hit", "info_hit"], ["Cash/hit", "info_cash"], ["Shot time", "info_rate"], ["Streak", "info_streak"],
			["Wind", "info_wind"], ["Wind effect", "info_wind_pen"], ["Time", "info_time"], ["Heat", "info_heat"]]:
		var row := _row(pair[0])
		row[0].size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row[0].custom_minimum_size = Vector2(106, 0)
		grid.add_child(row[0])
		set(pair[1], row[1])
		if pair[1] in ["info_time", "info_heat"]:
			twist_rows[pair[1]] = row[0]  # relabelled per range (Time/Heat, Slope/...)
	var tr := HBoxContainer.new()
	tr.add_theme_constant_override("separation", 3)
	v.add_child(tr)
	tr.add_child(_label("Target", "Muted"))
	type_btn = _small_btn("Paper", func():
		Game.cycle_target_type(1)
		Sfx.play("click", 0.1))
	type_btn.custom_minimum_size = Vector2(46, 14)
	tr.add_child(type_btn)
	type_desc = _label("", "Muted")
	type_desc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	type_desc.clip_text = true
	tr.add_child(type_desc)
	target_text = _label("")
	target_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	tr.add_child(target_text)
	target_bar = _bar("BarRed")
	v.add_child(target_bar)

	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 4)
	v.add_child(h)
	setup_btn = Button.new()
	setup_btn.text = "SET UP TARGET"
	setup_btn.custom_minimum_size = Vector2(104, 15)
	setup_btn.button_down.connect(func(): Game.setting_up = true)
	setup_btn.button_up.connect(func(): Game.setting_up = false)
	h.add_child(setup_btn)
	var bc := VBoxContainer.new()
	bc.alignment = BoxContainer.ALIGNMENT_CENTER
	bc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(bc)
	setup_bar = _bar("BarYellow")
	setup_bar.custom_minimum_size = Vector2(0, 8)
	bc.add_child(setup_bar)


func _step_lane(dir: int) -> void:
	var i := clampi(Game.lane + dir, 0, Game.frontier)
	if i != Game.lane:
		Game.set_lane(i)
		Sfx.play("click", 0.1)


# ---------------------------------------------------------------- right panel: tabs

func _build_right(r: Rect2) -> void:
	var v := _panel(r, "")
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 2)
	v.add_child(tabs)
	var group := ButtonGroup.new()
	for t in [["shop", "SHOP"], ["events", "EVENTS"], ["ammo", "AMMO"]]:
		var b := Button.new()
		b.text = t[1]
		b.theme_type_variation = "Tab"
		b.toggle_mode = true
		b.button_group = group
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 15)
		b.pressed.connect(func():
			_select_tab(t[0])
			Sfx.play("click", 0.05, -6.0))
		tabs.add_child(b)
		tab_btns[t[0]] = b
		var page := VBoxContainer.new()
		page.size_flags_vertical = Control.SIZE_EXPAND_FILL
		page.add_theme_constant_override("separation", 2)
		v.add_child(page)
		tab_pages[t[0]] = page
	_build_shop(_scroll_list(tab_pages.shop))
	_build_events(_scroll_list(tab_pages.events))
	_build_ammo(tab_pages.ammo)


func _select_tab(id: String) -> void:
	for k in tab_pages:
		tab_pages[k].visible = k == id
		tab_btns[k].set_pressed_no_signal(k == id)


func _build_shop(list: VBoxContainer) -> void:
	for u in Game.UPGRADES:
		var box := PanelContainer.new()
		box.theme_type_variation = "Inset"
		list.add_child(box)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 4)
		box.add_child(h)
		h.add_child(_icon(u.icon))
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 0)
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(col)
		var name := _wrap_label("")
		col.add_child(name)
		col.add_child(_wrap_label(u.desc, "Muted"))
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(42, 15)
		btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		btn.pressed.connect(func():
			if Game.buy(u.id):
				Sfx.play("buy", 0.02)
				_pop(box))
		h.add_child(btn)
		shop_rows.append({"def": u, "name": name, "btn": btn, "box": box})


func _build_events(list: VBoxContainer) -> void:
	for ev in Game.all_events():
		var box := PanelContainer.new()
		box.theme_type_variation = "Inset"
		list.add_child(box)
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 0)
		box.add_child(col)
		var top := HBoxContainer.new()
		top.add_theme_constant_override("separation", 3)
		col.add_child(top)
		var medal := _icon("trophy" if ev.get("final", false) else "target")
		top.add_child(medal)
		var name := _wrap_label(ev.name, "Gold" if ev.get("final", false) else "")
		name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top.add_child(name)
		var tt: String = "" if ev.get("target", "paper") == "paper" else Game.target_def(ev.target).name + " "
		top.add_child(_label("%s%dm" % [tt, ev.dist], "Muted"))
		var info := _wrap_label("", "Muted")
		col.add_child(info)
		var rv := HBoxContainer.new()
		rv.add_theme_constant_override("separation", 3)
		col.add_child(rv)
		var pics := []
		for rid in Game.event_rivals(ev):
			var pic := TextureRect.new()
			pic.texture = Art.icon(Game.portrait("rival_" + rid))
			pic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
			pic.custom_minimum_size = Vector2(18, 18)
			pic.tooltip_text = "%s\n%s" % [Game.RIVALS[rid].name, Game.RIVALS[rid].blurb]
			rv.add_child(pic)
			pics.append(pic)
		var rival_text := _wrap_label("", "Muted")
		rival_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		rv.add_child(rival_text)
		var bottom := HBoxContainer.new()
		col.add_child(bottom)
		var reward := _wrap_label("", "Money")
		reward.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		bottom.add_child(reward)
		var btn := Button.new()
		btn.text = "ENTER"
		btn.custom_minimum_size = Vector2(42, 15)
		btn.pressed.connect(func():
			if Game.enter_event(ev.id):
				Sfx.play("buy", 0.02))
		bottom.add_child(btn)
		event_rows.append({"def": ev, "box": box, "info": info, "btn": btn, "medal": medal, "reward": reward, "rival": rival_text})


func _build_ammo(page: VBoxContainer) -> void:
	ammo_header = _wrap_label("", "")
	page.add_child(ammo_header)
	ammo_locked_note = _label("The ammo bench opens in Act 2.\nWin the Local Club Shoot!", "Muted")
	page.add_child(ammo_locked_note)
	var list := _scroll_list(page)
	for a in Game.AMMO:
		var box := PanelContainer.new()
		box.theme_type_variation = "Inset"
		list.add_child(box)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 4)
		box.add_child(h)
		h.add_child(_icon("ammo_" + a.id))
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 0)
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(col)
		var name := _wrap_label("")
		col.add_child(name)
		col.add_child(_wrap_label(a.desc, "Muted"))
		var mbar := _bar("BarYellow")
		mbar.custom_minimum_size = Vector2(0, 4)
		col.add_child(mbar)
		var btns := VBoxContainer.new()
		btns.add_theme_constant_override("separation", 1)
		btns.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(btns)
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(46, 15)
		btn.pressed.connect(func():
			if not Game.ammo_unlocked.has(a.id):
				if Game.unlock_ammo(a.id):
					Sfx.play("levelup", 0.0, -4.0)
					_pop(box)
			elif Game.buy_ammo(a.id):
				Sfx.play("buy", 0.02)
				_pop(box))
		btns.add_child(btn)
		var use := Button.new()
		use.theme_type_variation = "Tab"
		use.toggle_mode = true
		use.custom_minimum_size = Vector2(46, 13)
		use.pressed.connect(func():
			Game.select_ammo(a.id)
			Sfx.play("click", 0.05))
		btns.add_child(use)
		ammo_rows.append({"def": a, "box": box, "name": name, "bar": mbar, "btn": btn, "use": use})


# ---------------------------------------------------------------- overlays

func _build_away_overlay() -> void:
	away_panel = PanelContainer.new()
	away_panel.custom_minimum_size = Vector2(220, 0)
	ui.add_child(away_panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	away_panel.add_child(v)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 4)
	v.add_child(h)
	h.add_child(_icon("trophy"))
	away_title = _label("", "Gold")
	h.add_child(away_title)
	away_bar = _bar("BarYellow")
	away_bar.custom_minimum_size = Vector2(0, 8)
	v.add_child(away_bar)
	away_time = _label("", "Muted")
	away_time.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(away_time)
	away_panel.visible = false


## Events are shot by the player in the scope minigame (the bot still simulates them).
func _on_event_started(ev: Dictionary) -> void:
	if _bot_running or _cli_args.has("simulate"):
		return
	_close_window()
	match_view = load("res://scripts/match.gd").new()
	match_view.setup(ev, Game.away_p, Game.stat("steadiness"))
	ui.add_child(match_view)
	Game.match_live = true
	match_view.finished.connect(func(): match_view = null)


func _on_event_finished(res: Dictionary) -> void:
	_result_queue.append(res)
	if result_card == null:
		_show_next_result()


func _show_next_result() -> void:
	if _result_queue.is_empty():
		return
	var res: Dictionary = _result_queue.pop_front()
	var ev: Dictionary = res.event
	result_card = PanelContainer.new()
	result_card.custom_minimum_size = Vector2(200, 0)
	ui.add_child(result_card)
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 2)
	result_card.add_child(v)
	var place_names := ["NO PODIUM", "1ST PLACE!", "2ND PLACE", "3RD PLACE"]
	var head := HBoxContainer.new()
	head.alignment = BoxContainer.ALIGNMENT_CENTER
	head.add_theme_constant_override("separation", 4)
	v.add_child(head)
	if res.place > 0:
		head.add_child(_icon("medal_%d" % res.place))
	var title := Art.label(place_names[res.place], Art.GOLD if res.place == 1 else (Art.PAPER if res.place > 0 else Art.MUTED), 22)
	head.add_child(title)
	var ename := _label(ev.name, "")
	ename.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(ename)
	v.add_child(_leaderboard(res.get("board", [])))
	var money := _label("+$%s   +%d rep%s%s" % [Game.fmt(res.cash), res.rep, "  (first win x2)" if res.first else "",
		("   +%d Presents" % res.presents) if res.get("presents", 0) > 0 else ""], "Money")
	money.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(money)
	var quote := _rival_quote(res)
	if quote != "":
		var q := _wrap_label(quote, "Muted")
		q.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		q.custom_minimum_size = Vector2(200, 0)
		v.add_child(q)
	for rid in res.get("settled", []):
		var g := _wrap_label("RIVALRY SETTLED: %s\n%s" % [Game.RIVALS[rid].name, Game.RIVALS[rid].gift], "Gold")
		g.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		g.custom_minimum_size = Vector2(200, 0)
		v.add_child(g)
	if res.act_up:
		var l := _label("ACT %d UNLOCKED: %s" % [Game.act, Game.act_name()], "Gold")
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(l)
	var ok := Button.new()
	ok.text = "NICE" if res.place > 0 else "OK"
	ok.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	ok.custom_minimum_size = Vector2(50, 15)
	v.add_child(ok)
	result_card.reset_size()
	var sz := result_card.get_combined_minimum_size()
	result_card.position = Vector2(round(320 - sz.x / 2.0), maxf(4.0, round(100 - sz.y / 2.0)))
	result_card.pivot_offset = sz / 2.0
	result_card.scale = Vector2(0.3, 0.3)
	create_tween().tween_property(result_card, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Sfx.play(["miss", "levelup", "bullseye", "cash"][res.place], 0.0)
	if res.place == 1 and not res.won_game:
		Sfx.jingle("victory")
	var close := func():
		if result_card == null:
			return
		result_card.queue_free()
		result_card = null
		if res.act_up:
			_travel_to_act()
		_show_next_result()
	ok.pressed.connect(close)
	get_tree().create_timer(9.0).timeout.connect(close)


## Final standings: rank, portrait (named rivals), name, hits. Your row is highlighted.
func _leaderboard(board: Array) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 1)
	for i in board.size():
		var o: Dictionary = board[i]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 4)
		box.add_child(row)
		row.add_child(_label("%d." % (i + 1), "Muted"))
		var pic := TextureRect.new()
		pic.custom_minimum_size = Vector2(18, 18)
		pic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		if o.id == "you":
			pic.texture = Art.icon(Game.portrait("you"))
		elif o.get("pic", "") != "":
			pic.texture = Art.icon(Game.portrait(o.pic))
		row.add_child(pic)
		var you: bool = o.id == "you"
		var n := _label(o.name, "Gold" if you else ("" if o.id != "" else "Muted"))
		n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		n.custom_minimum_size = Vector2(120, 0)
		row.add_child(n)
		row.add_child(_label("%d" % o.hits, "Gold" if you else "Muted"))
	return box


## One line from the rival who mattered most: whoever beat you, or the best one you beat.
func _rival_quote(res: Dictionary) -> String:
	var board: Array = res.get("board", [])
	var you_at := -1
	for i in board.size():
		if board[i].id == "you":
			you_at = i
	for i in board.size():
		var o: Dictionary = board[i]
		if o.id == "" or o.id == "you":
			continue
		var r: Dictionary = Game.RIVALS[o.id]
		if o.id in res.get("settled", []):
			return "%s: \"%s\"" % [r.name, r.settled]
		if i < you_at:
			return "%s: \"%s\"" % [r.name, r.win.pick_random()]
		return "%s: \"%s\"" % [r.name, r.lose.pick_random()]
	return ""


## Act up: if the new act is at a different range, fade out and rebuild the scene there.
func _travel_to_act() -> void:
	if Game.venue_id() == _built_venue or _bot_running:
		_arrive()
		return
	var fade := ColorRect.new()
	fade.color = Color("#191426")
	fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade.modulate.a = 0.0
	front.root.add_child(fade)
	var l := Art.label("ACT %d  -  %s" % [Game.act, Game.act_name()], Art.GOLD, 22)
	l.position = Vector2(round(320 - l.get_minimum_size().x / 2.0), 160)
	fade.add_child(l)
	_fade_and_reload(fade)


## Fade to the title card, then rebuild the scene at the (new) range.
func _fade_and_reload(fade: ColorRect) -> void:
	var tw := create_tween()
	tw.tween_property(fade, "modulate:a", 1.0, 0.7)
	tw.tween_interval(1.0)
	tw.tween_callback(func():
		Game.skip_title = true
		Game.save_game()
		get_tree().reload_current_scene())


## Travel to any unlocked range (a = its act). Your act, events and shop stay as they are.
func _travel_to_range(a: int) -> void:
	_close_window()
	Game.visit = 0 if a == Game.act else a
	Game.arrived_by_visit = true
	if _bot_running:
		return
	var fade := ColorRect.new()
	fade.color = Color("#191426")
	fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade.modulate.a = 0.0
	front.root.add_child(fade)
	var l := Art.label(Game.HOLIDAY_TITLE if a == Game.HOLIDAY_VISIT else Game.ACT_TITLES[a], Art.GOLD, 22)
	l.position = Vector2(round(320 - l.get_minimum_size().x / 2.0), 160)
	fade.add_child(l)
	_fade_and_reload(fade)


func _open_travel() -> void:
	var v := _open_window("TRAVEL", "land")
	v.add_child(_label("Visit any range you've unlocked. Your progress comes with you.", "Muted"))
	for a in range(1, 5):
		var ven: Dictionary = Game.VENUES[Game.ACT_VENUE[a]]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		v.add_child(row)
		var name := _label("%s  -  %s" % [ven.season, ven.name], "" if a <= Game.act else "Muted")
		name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(name)
		var twist := {"": "Calm", "mirage": "Heat shimmer", "slope": "Slopes", "squall": "Snow squalls"}
		row.add_child(_label(twist.get(ven.twist, ""), "Muted"))
		var b := Button.new()
		b.custom_minimum_size = Vector2(70, 15)
		if a > Game.act:
			b.text = "ACT %d" % a
			b.disabled = true
		elif a == Game.range_act() and not Game.at_holiday():
			b.text = "YOU'RE HERE"
			b.disabled = true
		else:
			b.text = "GO"
			b.pressed.connect(_travel_to_range.bind(a))
		row.add_child(b)
	if Game.holiday_active():
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		v.add_child(row)
		var name := _label("Holiday  -  Holiday Village", "Gold")
		name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(name)
		row.add_child(_label("Until Jan 6", "Muted"))
		var b := Button.new()
		b.custom_minimum_size = Vector2(70, 15)
		if Game.at_holiday():
			b.text = "YOU'RE HERE"
			b.disabled = true
		else:
			b.text = "GO"
			b.pressed.connect(_travel_to_range.bind(Game.HOLIDAY_VISIT))
		row.add_child(b)


## Holiday shop: festive cosmetics for Presents (event only). Bought items stay in the Locker.
## Left: the shooter at 2x wearing whatever you hover. Right: the items with their icons.
func _open_holiday_shop() -> void:
	var v := _open_window("HOLIDAY SHOP  -  Presents: %d" % Game.presents, "rep")
	window.position = Vector2(110, 14)  # taller than other windows: room for the whole catalogue
	window.size = Vector2(420, 300)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(h)
	var pv := PanelContainer.new()
	pv.theme_type_variation = "Inset"
	pv.custom_minimum_size = Vector2(156, 0)
	h.add_child(pv)
	var pvv := VBoxContainer.new()
	pv.add_child(pvv)
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(148, 64)
	pvv.add_child(holder)
	_preview = load("res://scripts/shooter_rig.gd").new()
	_preview.scale = Vector2(2, 2)
	_preview.position = Vector2(2, 4)
	holder.add_child(_preview)
	_preview_note = _wrap_label("", "Muted")
	pvv.add_child(_preview_note)
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 2)
	h.add_child(col)
	col.add_child(_wrap_label("Earn Presents from gift boxes at the Holiday Village and the Holiday Cup. Until Jan 6; items are yours to keep.", "Muted"))
	var list := _scroll_list(col)
	var slot_names := {"acc": "Accessory", "outfit": "Outfit", "rifle": "Rifle skin"}
	var first := {}
	for c in Game.COSMETICS:
		if not c.has("presents"):
			continue
		if first.is_empty():
			first = c
		var row := PanelContainer.new()
		row.theme_type_variation = "Inset"
		row.mouse_entered.connect(_shop_preview.bind(c))
		list.add_child(row)
		var rh := HBoxContainer.new()
		rh.add_theme_constant_override("separation", 4)
		row.add_child(rh)
		var ic := TextureRect.new()
		ic.texture = Art.icon("cos_" + c.id)
		ic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		ic.custom_minimum_size = Vector2(26, 18)
		rh.add_child(ic)
		var info := VBoxContainer.new()
		info.add_theme_constant_override("separation", 0)
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rh.add_child(info)
		info.add_child(_wrap_label(c.name, ""))
		info.add_child(_wrap_label(slot_names[c.slot], "Muted"))
		var b := Button.new()
		b.custom_minimum_size = Vector2(70, 15)
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b.mouse_entered.connect(_shop_preview.bind(c))
		if Game.cosmetic_owned(c):
			var on: bool = Game.equipped[c.slot] == c.id
			b.text = "WEARING" if on else "WEAR"
			b.disabled = on
			b.pressed.connect(func():
				Game.equip(c.id)
				Sfx.play("click", 0.05)
				_open_holiday_shop())
		else:
			b.text = "%d GIFTS" % int(c.presents)
			b.disabled = Game.presents < int(c.presents)
			b.pressed.connect(func():
				if Game.buy_cosmetic(c.id):
					Sfx.play("levelup", 0.0, -4.0)
					range_view.float_text("New in Locker: " + c.name, Vector2(320, 70), Art.GOLD)
					_open_holiday_shop())
		rh.add_child(b)
	list.add_child(_label("TREATS  -  buy as often as you like", "Gold"))
	for t in Game.TREATS:
		var row := PanelContainer.new()
		row.theme_type_variation = "Inset"
		row.mouse_entered.connect(_shop_preview.bind(t))
		list.add_child(row)
		var rh := HBoxContainer.new()
		rh.add_theme_constant_override("separation", 4)
		row.add_child(rh)
		var ic := TextureRect.new()
		ic.texture = Art.icon("treat_" + t.id)
		ic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		ic.custom_minimum_size = Vector2(26, 18)
		rh.add_child(ic)
		var info := VBoxContainer.new()
		info.add_theme_constant_override("separation", 0)
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rh.add_child(info)
		info.add_child(_wrap_label(t.name, ""))
		info.add_child(_wrap_label(t.desc, "Muted"))
		var b := Button.new()
		b.custom_minimum_size = Vector2(70, 15)
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b.mouse_entered.connect(_shop_preview.bind(t))
		b.text = "%d GIFTS" % int(t.presents)
		b.disabled = Game.presents < int(t.presents) or (t.id == "cocoa" and Game.cocoa_left >= Game.COCOA_MAX - 1.0)
		b.pressed.connect(func():
			var paid := Game.buy_treat(t.id)
			if paid < 0.0:
				return
			Sfx.play("buy", 0.02)
			if t.id == "giftcard":
				Sfx.play("cash", 0.0)
				range_view.float_text("Gift Card: +$" + Game.fmt(paid), Vector2(320, 70), Art.MONEY)
			else:
				range_view.float_text("Hot Cocoa: +50%% XP for %s" % Game.fmt_time(Game.cocoa_left), Vector2(320, 70), Art.GOLD)
			_open_holiday_shop())
		rh.add_child(b)
	_shop_preview(first)


## Show the shooter wearing a holiday item (on top of what they have equipped now).
func _shop_preview(c: Dictionary) -> void:
	if _preview == null or c.is_empty():
		return
	if not c.has("slot"):  # a treat: nothing to wear, just say what it does
		_preview.apply_cosmetics()
		var extra := ""
		if c.id == "cocoa" and Game.cocoa_left > 0.0:
			extra = "
Active: %s left" % Game.fmt_time(Game.cocoa_left)
		elif c.id == "giftcard":
			extra = "
Right now: about $%s" % Game.fmt(maxf(25.0, Game.income_per_sec() * 300.0))
		_preview_note.text = "%s
%s%s" % [c.name, c.desc, extra]
		return
	var e: Dictionary = Game.equipped.duplicate()
	e[c.slot] = c.id
	_preview.apply_cosmetics(e.outfit, e.rifle, e.acc)
	var state := "Owned" if Game.cosmetic_owned(c) else "%d Presents (you have %d)" % [int(c.presents), Game.presents]
	_preview_note.text = "%s
%s" % [c.name, state]


## Welcome to the act: banner, new range music, and what's new.
func _arrive() -> void:
	Sfx.play_music(Game.venue().music)
	if Game.arrived_by_visit:  # just a trip: a quiet banner, no "what's new"
		Game.arrived_by_visit = false
		range_view.banner(Game.range_title(), Art.GOLD)
		return
	range_view.banner("ACT %d - %s" % [Game.act, Game.act_name()], Art.GOLD)
	Sfx.play("levelup")
	var msgs := []
	match Game.act:
		2: msgs.append("Red Mesa: heat mirage! Shoot far at dawn and dusk. Ammo bench open + steel gongs!")
		3: msgs.append("Alpine Ridge: every lane has a slope. Steep lanes pay more. New target: clays!")
		4: msgs.append("The World Stage awaits. New target: moving plates!")
	for m in msgs:
		range_view.float_text(m, Vector2(320, 80), Art.PAPER)


func _show_victory() -> void:
	await get_tree().create_timer(1.5).timeout
	Sfx.jingle("victory")
	range_view.banner("WORLD CHAMPION!", Art.GOLD)
	range_view.confetti(160)
	var card := PanelContainer.new()
	ui.add_child(card)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	card.add_child(v)
	for line in [
		["You trained a backyard plinker into", ""],
		["the greatest long-range shooter alive.", ""],
		["Time: %s   Shots: %d   Accuracy: %d%%" % [Game.fmt_time(Game.play_time), Game.shots, int(100.0 * Game.hits / maxf(1.0, Game.shots))], "Muted"],
		["Best streak: %d   Bullseyes: %d" % [Game.best_streak, Game.bullseyes], "Muted"],
		["Thanks for playing!", "Gold"],
	]:
		var lb := _label(line[0], line[1])
		lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(lb)
	var b := Button.new()
	b.text = "KEEP SHOOTING"
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.pressed.connect(card.queue_free)
	v.add_child(b)
	card.reset_size()
	card.position = Vector2(round(320 - card.get_combined_minimum_size().x / 2.0), 84)

# ---------------------------------------------------------------- trophies, locker, toasts

func _build_meta_buttons() -> void:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 2)
	ui.add_child(h)
	meta_box = h
	locker_btn = _small_btn("LOCKER", func(): _open_locker())
	locker_btn.custom_minimum_size = Vector2(50, 15)
	h.add_child(locker_btn)
	trophy_btn = _small_btn("TROPHIES", func(): _open_trophies())
	trophy_btn.custom_minimum_size = Vector2(78, 15)
	h.add_child(trophy_btn)
	travel_btn = _small_btn("TRAVEL", func(): _open_travel())
	travel_btn.custom_minimum_size = Vector2(50, 15)
	travel_btn.visible = Game.act >= 2 or Game.holiday_active()  # needs somewhere to go
	h.add_child(travel_btn)
	h.move_child(travel_btn, 0)
	# holiday shop button sits under the cash panel, clear of the act header
	gifts_btn = _small_btn("GIFTS", func(): _open_holiday_shop())
	gifts_btn.custom_minimum_size = Vector2(60, 15)
	gifts_btn.visible = Game.holiday_active()
	gifts_btn.position = Vector2(4, 26)
	ui.add_child(gifts_btn)
	h.reset_size()
	h.position = Vector2(636 - h.get_combined_minimum_size().x, 4)


## Modal-ish window over the range. Returns its content box.
func _open_window(title: String, icon: String) -> VBoxContainer:
	_close_window()
	Sfx.play("click", 0.05)
	window = PanelContainer.new()
	window.position = Vector2(110, 22)
	window.size = Vector2(420, 174)
	ui.add_child(window)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 3)
	window.add_child(v)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 4)
	v.add_child(top)
	top.add_child(_icon(icon))
	var t := _label(title, "Gold")
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(t)
	top.add_child(_small_btn("X", _close_window))
	return v


func _close_window() -> void:
	if window:
		window.queue_free()
		window = null
		_preview = null


func _open_trophies() -> void:
	var v := _open_window("TROPHIES  %d / %d" % [Game.achieved.size(), Game.ACHIEVEMENTS.size()], "trophy")
	var bar := _bar("BarYellow")
	bar.value = float(Game.achieved.size()) / Game.ACHIEVEMENTS.size()
	v.add_child(bar)
	var list := _scroll_list(v)
	var group := ""
	for a in Game.ACHIEVEMENTS:
		if a.group != group:
			group = a.group
			list.add_child(_label(group.to_upper(), "Gold"))
		var done := Game.achieved.has(a.id)
		var box := PanelContainer.new()
		box.theme_type_variation = "Inset"
		list.add_child(box)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 5)
		box.add_child(h)
		h.add_child(_icon("medal_1" if done else "lock"))
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 0)
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(col)
		col.add_child(_label(a.name, "" if done else "Muted"))
		col.add_child(_label(a.desc, "Muted"))
		var rewards := Game.ach_rewards(a.id)
		if not rewards.is_empty():
			col.add_child(_label("Reward: " + ", ".join(rewards), "Money" if done else "Muted"))
		var p := Game.ach_progress(a.id)
		var right := VBoxContainer.new()
		right.alignment = BoxContainer.ALIGNMENT_CENTER
		right.custom_minimum_size = Vector2(70, 0)
		h.add_child(right)
		if done:
			right.add_child(_label("DONE", "Money"))
		elif p[1] > 1:
			var pl := _label("%s/%s" % [_short_num(p[0]), _short_num(p[1])], "")
			pl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			right.add_child(pl)
			var pb := _bar("BarBlue")
			pb.value = float(p[0]) / float(p[1])
			right.add_child(pb)


func _short_num(v) -> String:
	return Game.fmt(float(v)) if float(v) >= 1000.0 else str(int(v))


func _open_locker() -> void:
	_new_cosmetic = false
	var v := _open_window("LOCKER  -  cosmetic only, no stat bonus", "rep")
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(h)
	# live preview at 2x
	var pv := PanelContainer.new()
	pv.theme_type_variation = "Inset"
	pv.custom_minimum_size = Vector2(156, 0)
	h.add_child(pv)
	var pvv := VBoxContainer.new()
	pv.add_child(pvv)
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(148, 64)
	pvv.add_child(holder)
	_preview = load("res://scripts/shooter_rig.gd").new()
	_preview.scale = Vector2(2, 2)
	_preview.position = Vector2(2, 4)
	holder.add_child(_preview)
	_preview_note = _label("", "Muted")
	_preview_note.autowrap_mode = TextServer.AUTOWRAP_WORD
	_preview_note.custom_minimum_size = Vector2(146, 0)
	pvv.add_child(_preview_note)
	_locker_btns.clear()
	for slot in [["rifle", "RIFLE"], ["outfit", "OUTFIT"], ["acc", "EXTRA"]]:
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 1)
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(col)
		col.add_child(_label(slot[1], "Gold"))
		for c in Game.COSMETICS:
			if c.slot != slot[0]:
				continue
			var owned := Game.cosmetic_owned(c)
			var b := Button.new()
			b.theme_type_variation = "Tab"
			b.custom_minimum_size = Vector2(0, 14)
			b.text = c.name if owned else "? ? ?"
			b.clip_text = true
			b.pressed.connect(func():
				if Game.equip(c.id):
					Sfx.play("buy", 0.02)
					_refresh_locker())
			b.mouse_entered.connect(func(): _locker_hover(c))
			b.mouse_exited.connect(func(): _locker_hover({}))
			col.add_child(b)
			_locker_btns[c.id] = b
	_refresh_locker()


func _refresh_locker() -> void:
	for id in _locker_btns:
		var c := Game.cosmetic_def(id)
		var b: Button = _locker_btns[id]
		var on: bool = Game.equipped[c.slot] == id
		var owned := Game.cosmetic_owned(c)
		b.toggle_mode = true
		b.set_pressed_no_signal(on)
		b.disabled = not owned
		b.text = ("> " + c.name) if on else (c.name if owned else "? ? ?")
		for k in ["font_color", "font_pressed_color", "font_hover_pressed_color", "font_hover_color"]:
			if on:
				b.add_theme_color_override(k, Art.GOLD)
			else:
				b.remove_theme_color_override(k)
	_locker_hover({})


## Hovering an item previews it; locked items say how to earn them.
func _locker_hover(c: Dictionary) -> void:
	if _preview == null:
		return
	var e: Dictionary = Game.equipped.duplicate()
	if c.is_empty():
		_preview_note.text = "Hover to preview. Click to equip."
	elif Game.cosmetic_owned(c):
		e[c.slot] = c.id
		_preview_note.text = c.name
	else:
		if c.has("presents"):
			_preview_note.text = "Holiday shop: %d Presents\n(December event)" % int(c.presents)
		else:
			var a := Game.ach_def(c.ach)
			_preview_note.text = "Locked: earn \"%s\"\n%s" % [a.name, a.desc]
	_preview.apply_cosmetics(e.outfit, e.rifle, e.acc)


func _on_achievement(id: String) -> void:
	_toast_queue.append(id)
	if not Game.ach_rewards(id).is_empty():
		_new_cosmetic = true
	if _toast == null:
		_show_toast()


func _show_toast() -> void:
	if _toast_queue.is_empty():
		return
	var a := Game.ach_def(_toast_queue.pop_front())
	_toast = PanelContainer.new()
	ui.add_child(_toast)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 5)
	_toast.add_child(h)
	h.add_child(_icon("trophy"))
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 0)
	h.add_child(col)
	col.add_child(_label("ACHIEVEMENT UNLOCKED", "Gold"))
	col.add_child(_label(a.name))
	var rewards := Game.ach_rewards(a.id)
	if not rewards.is_empty():
		col.add_child(_label("New in Locker: " + ", ".join(rewards), "Money"))
	_toast.reset_size()
	var w := _toast.get_combined_minimum_size().x
	_toast.position = Vector2(640, 44)
	Sfx.play("bullseye", 0.0, -2.0)
	var t := _toast
	var tw := create_tween()
	tw.tween_property(t, "position:x", 636 - w, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(3.2)
	tw.tween_property(t, "position:x", 642, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(func():
		t.queue_free()
		_toast = null
		_show_toast())


# ---------------------------------------------------------------- per-frame refresh

func _process(delta: float) -> void:
	# keyboard: hold space to set up the target
	if Input.is_key_pressed(KEY_SPACE) and not setup_btn.button_pressed:
		Game.setting_up = true
	elif not setup_btn.button_pressed:
		Game.setting_up = false
	if not Game.away.is_empty():
		Game.setting_up = false

	_refresh_hud(delta)
	_refresh_stats()
	_refresh_range()
	if tab_pages.shop.visible:
		_refresh_shop()
	if tab_pages.events.visible:
		_refresh_events()
	if tab_pages.ammo.visible:
		_refresh_ammo()
	_refresh_tab_hints()
	_refresh_away()


func _refresh_hud(delta: float) -> void:
	# cash counts up smoothly instead of jumping
	_shown_cash = lerpf(_shown_cash, Game.cash, minf(1.0, delta * 12.0))
	if absf(_shown_cash - Game.cash) < 0.05:
		_shown_cash = Game.cash
	cash_label.text = "$" + Game.fmt(_shown_cash)
	rep_label.text = str(Game.rep)
	streak_label.text = "STREAK %d  x%.1f" % [Game.streak, Game.streak_mult()] if Game.streak > 0 else ""
	if Game.streak > _shown_streak and Game.streak > 0:
		_pop(streak_label)
	_shown_streak = Game.streak
	var has_ammo := Game.rounds > 0 and Game.loaded != ""
	ammo_panel.visible = has_ammo
	if has_ammo:
		ammo_icon.texture = Art.icon("ammo_" + Game.loaded)
		ammo_label.text = "%s %d" % [Game.ammo_def(Game.loaded).name, Game.rounds]
		ammo_label.theme_type_variation = "Red" if Game.rounds <= 5 else ""
		ammo_panel.reset_size()
		ammo_panel.position = Vector2(636 - ammo_panel.size.x, 24)
	trophy_btn.text = "TROPHIES %d/%d" % [Game.achieved.size(), Game.ACHIEVEMENTS.size()]
	if gifts_btn.visible:
		gifts_btn.text = "GIFTS %d" % Game.presents
		if Game.cocoa_left > 0.0:
			gifts_btn.text += "  COCOA %dm" % int(ceil(Game.cocoa_left / 60.0))
	meta_box.reset_size()
	meta_box.position = Vector2(636 - meta_box.size.x, 4)
	locker_btn.text = "LOCKER!" if _new_cosmetic else "LOCKER"


func _refresh_stats() -> void:
	for id in stat_rows:
		var s: Dictionary = Game.stats[id]
		stat_rows[id].lvl.text = "Lv %d" % s.lvl
		stat_rows[id].bar.value = s.xp / Game.xp_needed(s.lvl)
	rec_acc.text = "%d%%" % int(round(100.0 * Game.hits / maxf(1.0, Game.shots)))
	rec_bull.text = str(Game.bullseyes)
	rec_streak.text = str(Game.best_streak)
	rec_best.text = "%dm" % int(Game.best_hit)


func _refresh_range() -> void:
	lane_value.text = "%dm" % int(Game.distance)
	lane_prev.disabled = Game.lane <= 0
	lane_next.disabled = Game.lane >= Game.frontier
	record_value.text = "Record %dm" % Game.LANES[Game.frontier]
	if Game.at_max_lane():
		push_text.text = "Max distance reached!"
		push_text.theme_type_variation = "Gold"
		push_count.text = ""
		push_bar.value = 1.0
	elif Game.at_act_cap():
		push_text.text = "Win the %s to go further" % Game.act_final().name
		push_text.theme_type_variation = "Gold"
		push_count.text = ""
		push_bar.value = 1.0
	else:
		var nxt: int = Game.LANES[Game.frontier + 1]
		if Game.lane == Game.frontier:
			push_text.text = "Hits here unlock %dm" % nxt
			push_text.theme_type_variation = "Muted"
		else:
			push_text.text = "Shoot at %dm to push on" % Game.LANES[Game.frontier]
			push_text.theme_type_variation = "Red"
		push_count.text = "%d/%d" % [Game.frontier_clears, Game.clears_needed()]
		push_bar.value = float(Game.frontier_clears) / Game.clears_needed()
	var hc := Game.hit_chance()
	info_hit.text = "%d%%" % int(round(hc * 100.0))
	info_hit.theme_type_variation = "Money" if hc >= 0.5 else ("Gold" if hc >= 0.25 else "Red")
	info_cash.text = "$" + Game.fmt(Game.cash_per_hit())
	info_rate.text = "%.2fs" % Game.shot_interval()
	info_streak.text = "x%.1f" % Game.streak_mult()
	info_streak.theme_type_variation = "Gold" if Game.streak >= 5 else ""
	if not Game.wind_on():
		info_wind.text = "still"
		info_wind.theme_type_variation = "Muted"
		info_wind_pen.text = "-"
		info_wind_pen.theme_type_variation = "Muted"
	else:
		var w := int(round(absf(Game.wind)))
		info_wind.text = "calm" if w < 1 else ("<< %dmph" % w if Game.wind < 0.0 else "%dmph >>" % w)
		info_wind.theme_type_variation = ["Money", "Gold", "Red"][Game.wind_level()]
		var pen := int(round(Game.wind_penalty() * 100.0))
		info_wind_pen.text = "-%d%%" % pen
		info_wind_pen.theme_type_variation = "Money" if pen < 5 else ("Gold" if pen < 15 else "Red")

	var twist: String = Game.venue().twist
	for k in twist_rows:
		twist_rows[k].visible = twist != ""
	if twist == "mirage":
		twist_rows.info_time.get_child(0).text = "Time"
		twist_rows.info_heat.get_child(0).text = "Heat"
		info_time.text = Game.time_of_day_name()
		info_time.theme_type_variation = "Gold" if Game.heat() < 0.15 else ""
		var mp := int(round(Game.mirage_penalty() * 100.0))
		info_heat.text = "-%d%%" % mp
		info_heat.theme_type_variation = "Money" if mp < 5 else ("Gold" if mp < 15 else "Red")
	elif twist == "squall":
		twist_rows.info_time.get_child(0).text = "Snow"
		twist_rows.info_heat.get_child(0).text = "Visibility"
		var sq := Game.squall()
		info_time.text = "squall!" if sq > 0.6 else ("heavy" if sq > 0.25 else "light")
		info_time.theme_type_variation = "Red" if sq > 0.6 else ("Gold" if sq > 0.25 else "Money")
		var vp := int(round(Game.squall_penalty() * 100.0))
		info_heat.text = "-%d%%" % vp
		info_heat.theme_type_variation = "Money" if vp < 5 else ("Gold" if vp < 15 else "Red")
	elif twist == "slope":
		twist_rows.info_time.get_child(0).text = "Slope"
		twist_rows.info_heat.get_child(0).text = "Slope effect"
		var a := Game.slope_of()
		info_time.text = "flat" if a == 0 else ("up %d deg" % a if a > 0 else "down %d deg" % -a)
		info_time.theme_type_variation = "Gold" if absf(a) >= 12 else ""
		var sp := int(round(Game.slope_penalty() * 100.0))
		info_heat.text = "-%d%%" % sp
		info_heat.theme_type_variation = "Money" if sp < 5 else ("Gold" if sp < 15 else "Red")

	var away := not Game.away.is_empty()
	var up := Game.target_hp > 0
	target_bar.value = float(Game.target_hp) / float(maxi(1, Game.target_max)) if up else 0.0
	target_text.text = "%d / %d" % [Game.target_hp, Game.target_max] if up else ("auto..." if Game.lvl("hand") > 0 else "none")
	target_text.theme_type_variation = "" if up else "Red"
	var sel := Game.target_def(Game.target_type)
	var multi := 0
	for t in Game.TARGETS:
		if Game.target_available(t):
			multi += 1
	type_btn.text = sel.name
	type_btn.disabled = multi <= 1
	# hint the description, or that the change applies to the next target
	if up and Game.current_type != Game.target_type:
		type_desc.text = "next target"
		type_desc.theme_type_variation = "Gold"
	else:
		type_desc.text = "click to change" if multi > 1 and type_btn.is_hovered() else ""
		type_desc.theme_type_variation = "Muted"
	type_btn.tooltip_text = sel.desc
	setup_bar.value = Game.setup_progress
	setup_btn.disabled = up or away
	setup_btn.text = "AT EVENT..." if away else ("SHOOTING..." if up else "SET UP TARGET")


func _refresh_shop() -> void:
	for row in shop_rows:
		var u: Dictionary = row.def
		row.box.visible = Game.upgrade_available(u)
		var l := Game.lvl(u.id)
		var mx := Game.upgrade_max(u)
		var label: String = u.name
		if u.id == "scope":
			label += " (%s)" % Game.SCOPE_NAMES[l]
		elif mx > 1:
			label += " %d/%d" % [l, mx]
		row.name.text = label
		var cost := Game.upgrade_cost(u)
		row.btn.text = "MAX" if cost == INF else "$" + Game.fmt(cost)
		row.btn.disabled = cost == INF or Game.cash < cost


func _refresh_events() -> void:
	for row in event_rows:
		var ev: Dictionary = row.def
		row.box.visible = Game.event_visible(ev)
		if not row.box.visible:
			continue
		var miss := Game.event_missing(ev)
		var wins := int(Game.event_wins.get(ev.id, 0))
		if wins > 0:
			row.medal.texture = Art.icon("medal_1")
			row.reward.text = "$%s  +1 rep  (repeat)" % Game.fmt(ev.cash * Game.REPEAT_CASH)
		else:
			row.reward.text = "$%s  +%d rep" % [Game.fmt(ev.cash), ev.rep * 2]
		if ev.get("holiday", false):
			row.reward.text += "  +%d Presents" % int(ev.presents)
		if not miss.is_empty():
			row.info.text = "Needs " + ", ".join(miss)
			row.info.theme_type_variation = "Red"
		elif Game.cooldown_left(ev) > 0.0:
			row.info.text = "Next one in %s" % Game.fmt_time(Game.cooldown_left(ev))
			row.info.theme_type_variation = "Muted"
		else:
			var wc := Game.event_win_chance(ev)
			row.info.text = "Win %d%%  -  %ds  -  %d shots" % [int(round(wc * 100.0)), int(ev.dur), ev.shots]
			row.info.theme_type_variation = "Money" if wc >= 0.5 else ("Gold" if wc >= 0.2 else "Muted")
		row.btn.disabled = not Game.can_enter(ev)
		row.btn.text = "ENTER" if Game.away.is_empty() else "AWAY"
		_refresh_rival_line(row.rival, ev)


## "vs Rosa 1/3" per rival, plus how today's conditions treat them (green = good for you).
func _refresh_rival_line(l: Label, ev: Dictionary) -> void:
	var parts := []
	var mood := 0
	for rid in Game.event_rivals(ev):
		var r: Dictionary = Game.RIVALS[rid]
		var first: String = r.name.split(" ")[0]
		if Game.rival_settled(rid):
			parts.append("%s (settled)" % first)
		else:
			parts.append("%s %d/%d" % [first, int(Game.rival_beats.get(rid, 0)), int(r.settle)])
		var m: Array = Game.rival_mod(rid, ev)
		if m[1] != "":
			parts.append(m[1])
			mood += int(m[0])
	l.text = "vs " + "  -  ".join(parts)
	l.theme_type_variation = "Money" if mood < 0 else ("Red" if mood > 0 else "Muted")


func _refresh_ammo() -> void:
	var open := Game.act >= 2
	ammo_locked_note.visible = not open
	if Game.rounds > 0 and Game.loaded != "":
		ammo_header.text = "Active: %s  (%d left)" % [Game.ammo_def(Game.loaded).name, Game.rounds]
		ammo_header.theme_type_variation = "Gold"
	elif Game.loaded != "":
		ammo_header.text = "Active: %s  (empty - buy more)" % Game.ammo_def(Game.loaded).name
		ammo_header.theme_type_variation = "Red"
	else:
		ammo_header.text = "Standard rounds (press USE to pick an ammo)"
		ammo_header.theme_type_variation = "Muted"
	for row in ammo_rows:
		var a: Dictionary = row.def
		row.box.visible = open and Game.act >= a.act - 1  # show next act's ammo as a teaser
		if not row.box.visible:
			continue
		var m: Dictionary = Game.mastery[a.id]
		var unlocked := Game.ammo_unlocked.has(a.id)
		row.name.text = a.name + ("  M%d  x%d" % [m.lvl, Game.ammo_count(a.id)] if unlocked else "")
		var active: bool = Game.loaded == a.id
		row.use.visible = unlocked
		row.use.set_pressed_no_signal(active)
		row.use.text = "ACTIVE" if active else "USE"
		row.bar.value = 1.0 if m.lvl >= Game.MASTERY_MAX else m.xp / Game.mastery_needed(m.lvl)
		row.bar.visible = unlocked
		if not Game.ammo_available(a):
			row.btn.text = "ACT %d" % a.act
			row.btn.disabled = true
		elif not unlocked:
			row.btn.text = "%d rep" % a.unlock
			row.btn.disabled = Game.rep < a.unlock
		else:
			row.btn.text = "$" + Game.fmt(Game.ammo_price(a))
			row.btn.disabled = Game.cash < Game.ammo_price(a)
		row.box.modulate = Color(1.15, 1.15, 1.0) if active else Color.WHITE


## A "!" on a tab when there's something new to do there.
func _refresh_tab_hints() -> void:
	var ev_ready := false
	for ev in Game.all_events():
		if Game.can_enter(ev) and not Game.event_wins.has(ev.id):
			ev_ready = true
	var ammo_ready := false
	for a in Game.AMMO:
		if Game.ammo_available(a) and not Game.ammo_unlocked.has(a.id) and Game.rep >= a.unlock:
			ammo_ready = true
	tab_btns.events.text = "EVENTS!" if ev_ready else "EVENTS"
	tab_btns.ammo.text = "AMMO!" if ammo_ready else "AMMO"


func _refresh_away() -> void:
	var away := not Game.away.is_empty()
	away_panel.visible = away and match_view == null
	if away:
		away_title.text = "At the %s" % Game.away.name
		away_bar.value = 1.0 - Game.away_left / float(Game.away.dur)
		away_time.text = "%dm, %d shots  -  back in %ds" % [Game.away.dist, Game.away.shots, int(ceil(Game.away_left))]
		away_panel.reset_size()
		away_panel.position = Vector2(round(320 - away_panel.size.x / 2.0), 40)


# ---------------------------------------------------------------- juice

func _pop(c: Control) -> void:
	c.pivot_offset = c.size / 2.0
	var tw := create_tween()
	tw.tween_property(c, "modulate", Color(1.6, 1.6, 1.6), 0.05)
	tw.tween_property(c, "modulate", Color.WHITE, 0.2)


func _on_stat_leveled(id: String, l: int) -> void:
	Sfx.play("levelup", 0.0, -2.0)
	var row: Dictionary = stat_rows[id]
	_pop(row.box)
	var t := Art.label("%s up! Lv %d" % [Game.STATS[id].name, l], Art.GOLD)
	ui.add_child(t)
	t.position = row.box.global_position + Vector2(row.box.size.x - t.get_minimum_size().x - 4, -2)
	var tw := create_tween()
	tw.tween_property(t, "position:y", t.position.y - 10, 0.8).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(t, "modulate:a", 0.0, 0.3).set_delay(0.6)
	tw.tween_callback(t.queue_free)


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_LEFT, KEY_A:
				_step_lane(-1)
			KEY_RIGHT, KEY_D:
				_step_lane(1)
			KEY_ESCAPE:
				if front.settings_open():
					front.close_settings()
				elif window:
					_close_window()
				elif front.title == null:
					front.open_settings()
			KEY_F11:
				Prefs.toggle_fullscreen()
		# dev cheats exist only in editor/debug builds, never in what players download
		if OS.is_debug_build():
			match e.keycode:
				KEY_F1:
					Game.time_scale = 10.0 if Game.time_scale == 1.0 else 1.0
				KEY_F2:
					Game.cash += 1000.0
				KEY_F3:
					Game.rep += 10
				KEY_F9:
					Game.reset_all()
					get_tree().reload_current_scene()


# ---------------------------------------------------------------- dev: bot playtest
# Plays like a sensible player: holds setup, picks lanes, buys upgrades,
# enters events when the odds are decent, unlocks and loads ammo.

func _run_bot(minutes: float, push_ratio: float = 0.5) -> void:
	_bot_running = true  # acts change in place (no scene reload) while the bot plays
	Game.no_save = true
	var ts := Game.time_scale
	Game.reset_state()  # always start from a brand-new game (save file untouched)
	Game.time_scale = ts
	Game.lane_unlocked.connect(func(i): print("  t=%5.1fm RECORD %dm" % [_bot_t / 60.0, Game.LANES[i]]))
	Game.event_finished.connect(func(r): print("  t=%5.1fm EVENT %s -> place %d (%d/%d) +$%s +%d rep%s" % [
		_bot_t / 60.0, r.event.name, r.place, r.hits, r.shots, Game.fmt(r.cash), r.rep, "  ACT UP" if r.act_up else ""]))
	Game.game_won.connect(func(): print("  t=%5.1fm *** GAME WON ***" % (_bot_t / 60.0)))
	Game.act_changed.connect(func(a): print("  t=%5.1fm ACT %d" % [_bot_t / 60.0, a]))
	Game.achievement_unlocked.connect(func(id): print("  t=%5.1fm ACH %s" % [_bot_t / 60.0, Game.ach_def(id).name]))
	var game_t := 0.0
	var next_log := 0.0
	var start_ms := Time.get_ticks_msec()
	print("BOT start speed=%s" % Game.time_scale)
	while game_t < minutes * 60.0 and not Game.won:
		await get_tree().process_frame
		game_t += get_process_delta_time() * Game.time_scale
		_bot_t = game_t
		if not Game.away.is_empty():
			continue
		Game.setting_up = true
		# events: final when odds are fair, side events when likely to win
		for ev in Game.EVENTS:
			if Game.can_enter(ev) and Game.heat() < 0.15:  # like a player: compete in the cool hours
				var wc := Game.event_win_chance(ev)
				var is_final: bool = ev.get("final", false) and ev.act == Game.act
				var fresh := not Game.event_wins.has(ev.id)
				# repeats only when it's the act's final or we still need rep for ammo
				var want_rep := false
				for a in Game.AMMO:
					if Game.ammo_available(a) and not Game.ammo_unlocked.has(a.id):
						want_rep = true
				# windy event? swap to Heavy Grain first and re-check the odds
				if Game.ammo_unlocked.has("heavy") and not Game.ammo_on("heavy") \
						and Game.wind_penalty(float(ev.dist), float(ev.wind)) > 0.08 \
						and Game.cash > Game.ammo_price(Game.ammo_def("heavy")) * 2.0:
					var before := Game.loaded
					var before_rounds := Game.rounds
					Game.loaded = "heavy"
					Game.rounds = 1
					var wc_heavy := Game.event_win_chance(ev)
					Game.loaded = before
					Game.rounds = before_rounds
					if wc_heavy > wc + 0.05:
						Game.load_ammo("heavy")
						wc = wc_heavy
				if (is_final and wc > 0.3) or (fresh and wc > 0.5) or (want_rep and wc > 0.8 and ev.act == Game.act):
					Game.enter_event(ev.id)
					break
		if not Game.away.is_empty():
			continue
		# ammo: unlock what we can, keep something loaded
		for a in Game.AMMO:
			Game.unlock_ammo(a.id)
		if Game.rounds <= 0:
			var pick := ""
			for pref in ["hand", "heavy", "match"]:
				if Game.ammo_unlocked.has(pref):
					pick = pref
					break
			if pick != "" and Game.cash > Game.ammo_price(Game.ammo_def(pick)) * 4.0:
				Game.load_ammo(pick)
		# lane with best expected cash per shot, counting the average streak bonus
		var best_i := 0
		var best_v := 0.0
		var vals := []
		for i in Game.frontier + 1:
			var dd: float = Game.LANES[i]
			var p := Game.hit_chance(dd)
			var avg_streak := minf(30.0, p / maxf(0.02, 1.0 - p))
			var v := p * Game.cash_per_hit(dd) * Game.streak_mult(int(avg_streak))
			vals.append(v)
			if v > best_v:
				best_v = v
				best_i = i
		var pushing: bool = not Game.at_act_cap() and vals[Game.frontier] >= best_v * push_ratio
		# like a real player: if the act final needs a longer record, go for it, but wait out strong gusts
		var fin := Game.act_final()
		if not fin.is_empty() and not Game.at_act_cap() and Game.LANES[Game.frontier] < int(fin.need.get("record", 0)):
			var rec_d := float(Game.LANES[Game.frontier])
			pushing = Game.wind_penalty(rec_d) < 0.12 and Game.mirage_penalty(rec_d) < 0.08
		var lane_pick := Game.frontier if pushing else best_i
		if lane_pick != Game.lane and (Game.target_hp == Game.target_max or Game.target_hp <= 0):
			Game.set_lane(lane_pick)
		# target type: best expected value at this lane (clays cost extra setups)
		var best_t := "paper"
		var best_tv := 0.0
		for t in Game.TARGETS:
			if not Game.target_available(t):
				continue
			var tv := Game.hit_chance(Game.distance, INF, t.id) * Game.cash_per_hit(Game.distance, t.id)
			if t.id == "clay":
				tv *= 0.7
			if pushing:
				tv = Game.hit_chance(Game.distance, INF, t.id)  # pushing records: just land hits
			if tv > best_tv:
				best_tv = tv
				best_t = t.id
		Game.target_type = best_t
		var cheapest = null
		for u in Game.UPGRADES:
			if not Game.upgrade_available(u):
				continue  # e.g. mountain-only gear while at home
			if cheapest == null or Game.upgrade_cost(u) < Game.upgrade_cost(cheapest):
				cheapest = u
		if cheapest != null and Game.can_buy(cheapest):
			Game.buy(cheapest.id)
		if game_t >= next_log:
			next_log += 120.0
			print("t=%5.1fm act=%d cash=%s rep=%d record=%d lane=%d hit=%d%% wind=%d aim=%d steady=%d ammo=%s:%d" % [
				game_t / 60.0, Game.act, Game.fmt(Game.cash), Game.rep, Game.LANES[Game.frontier], int(Game.distance),
				int(Game.hit_chance() * 100), int(Game.wind), Game.stat("aim"), Game.stat("steadiness"), Game.loaded, Game.rounds])
	print("BOT achievements: %d/%d  stats=%s" % [Game.achieved.size(), Game.ACHIEVEMENTS.size(), str(Game.stats)])
	print("BOT done: %.0f game-min in %.0fs real, %d nodes alive" % [game_t / 60.0, (Time.get_ticks_msec() - start_ms) / 1000.0, get_tree().get_node_count()])
	var counts := {}
	var stack: Array[Node] = [get_tree().root]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		var key := "%s<%s" % [n.get_class(), n.get_parent().name if n.get_parent() else "-"]
		counts[key] = counts.get(key, 0) + 1
		stack.append_array(n.get_children())
	for k in counts:
		if counts[k] > 20:
			print("  nodes: %s x%d" % [k, counts[k]])
	get_tree().quit()


# ---------------------------------------------------------------- dev: CLI
# usage: godot --path . -- --shot=out.png --wait=4 --auto --cash=500 --lvl_scope=2 --frontier=5 --act=2

func _handle_cli() -> void:
	if not OS.is_debug_build():
		return  # test tooling is for development only
	var args := {}
	for a in OS.get_cmdline_user_args():
		var kv: PackedStringArray = a.trim_prefix("--").split("=")
		args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	_cli_args = args
	if args.has("shot"):
		Game.no_save = true
	if args.has("cash"):
		Game.cash = float(args.cash)
	if args.has("rep"):
		Game.rep = int(args.rep)
	if args.has("act"):
		Game.act = int(args.act)
		_update_act_label()
	if args.has("auto"):
		Game.levels["hand"] = 1
	for k in args:
		if k.begins_with("set_"):  # any Game variable, e.g. --set_hits=5000 --set_best_hit=800.0
			Game.set(k.trim_prefix("set_"), str_to_var(args[k]))
		if k.begins_with("lvl_"):
			Game.levels[k.trim_prefix("lvl_")] = int(args[k])
		if k.begins_with("stat_"):
			Game.stats[k.trim_prefix("stat_")].lvl = int(args[k])
	if args.has("frontier"):
		Game.frontier = int(args.frontier)
		Game.set_lane(Game.frontier)
	if args.has("lane"):
		Game.set_lane(int(args.lane))
	if args.has("wind"):
		Game.wind = float(args.wind)
		Game._wind_target = Game.wind
		Game._wind_timer = 999.0
	if args.has("unlock_ammo"):
		for a in Game.AMMO:
			Game.ammo_unlocked[a.id] = true
	if args.has("load"):
		Game.loaded = args.load
		Game.rounds = Game.BATCH
	if args.has("ach"):
		var n := int(args.ach)  # unlock the first N achievements (silently)
		for i in mini(n, Game.ACHIEVEMENTS.size()):
			Game.achieved[Game.ACHIEVEMENTS[i].id] = true
	if args.has("equip"):
		for id in args.equip.split(","):
			Game.equip(id)
	if args.has("open"):
		if args.open == "trophies":
			_open_trophies()
		elif args.open == "locker":
			_open_locker()
		elif args.open == "travel":
			_open_travel()
		elif args.open == "gifts":
			_open_holiday_shop()
	if args.has("toast"):
		_on_achievement(args.toast)
	if args.has("type"):
		Game.target_type = args.type
	if args.has("trailer"):
		var t: Node = load("res://scripts/trailer.gd").new()
		add_child(t)
		t.run(self)
		return
	if args.has("record"):
		# capture what the engine actually plays (catches import/loop bugs, not just the file)
		var rec := AudioEffectRecord.new()
		AudioServer.add_bus_effect(0, rec)
		rec.set_recording_active(true)
		Sfx.play_music(args.get("music", "range_day"))
		print("driver=", AudioServer.get_driver_name(), " mix_rate=", AudioServer.get_mix_rate())
		for i in int(float(args.get("secs", "6")) * 2):
			await get_tree().create_timer(0.5).timeout
			print("t=%.1f master=%.1f dB music=%.1f dB playing=%s" % [i * 0.5,
				AudioServer.get_bus_peak_volume_left_db(0, 0),
				AudioServer.get_bus_peak_volume_left_db(AudioServer.get_bus_index("Music"), 0),
				Sfx._music.playing])
		rec.set_recording_active(false)
		rec.get_recording().save_to_wav(args.record)
		get_tree().quit()
		return
	if args.has("travel"):  # dev: act up right now and travel to the next range
		Game.act += 1
		_travel_to_act()
	if args.has("clean"):  # dev: hide every panel for marketing shots of the range
		ui.visible = false
	if args.has("goto"):  # dev: travel to an unlocked range as if pressing GO
		_travel_to_range(int(args.goto))
	if args.has("rain"):
		range_view._raining = true
		range_view._shower_t = 999.0
		range_view.weather.rain = 0.6
	if args.has("title"):
		front.show_title()
		if args.has("press_start"):  # simulate clicking CONTINUE/NEW GAME after a moment
			await get_tree().create_timer(1.0).timeout
			front.start_game()
			print("pressed start")
	if args.has("settings"):
		front.open_settings()
	if args.has("tip"):
		front.tips_enabled = true
		for t in front.TIPS:
			if t.id == args.tip:
				front._show_tip(t)
	if args.has("tab"):
		_select_tab(args.tab)
		if args.has("scroll"):  # dev: scroll the tab's list, e.g. --scroll=300
			await get_tree().process_frame
			var sc: ScrollContainer = tab_pages[args.tab].get_child(0) as ScrollContainer
			if sc:
				sc.scroll_vertical = int(args.scroll)
	if args.has("event"):
		Game.enter_event(args.event)
	if args.has("target"):
		Game.target_max = Game.durability()
		Game.target_hp = Game.target_max
		Game.shot_timer = -999.0
		Game.target_ready.emit()
	if args.has("speed"):
		Game.time_scale = float(args.speed)
	if args.has("bot"):
		_run_bot(float(args.get("minutes", "30")), float(args.get("push", "0.5")))
	if args.has("shot"):
		await get_tree().create_timer(float(args.get("wait", "3"))).timeout
		var n := int(args.get("burst", "1"))
		for i in n:
			await RenderingServer.frame_post_draw
			var path: String = args.shot if n == 1 else args.shot.replace(".png", "_%02d.png" % i)
			get_viewport().get_texture().get_image().save_png(path)
			if n > 1:
				await get_tree().create_timer(float(args.get("gap", "0.05"))).timeout
		get_tree().quit()
