class_name UITheme
extends RefCounted
## Builds the pixel-art UI theme from the generated 9-slice textures.


static func _sb(name: String, margin: int, content: Array) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = Art.ui(name)
	s.texture_margin_left = margin
	s.texture_margin_right = margin
	s.texture_margin_top = margin
	s.texture_margin_bottom = margin
	s.content_margin_left = content[0]
	s.content_margin_top = content[1]
	s.content_margin_right = content[2]
	s.content_margin_bottom = content[3]
	return s


static func _btn(name: String, pressed := false) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = Art.ui(name)
	s.texture_margin_left = 3
	s.texture_margin_right = 3
	s.texture_margin_top = 3
	s.texture_margin_bottom = 4
	s.content_margin_left = 5
	s.content_margin_right = 5
	s.content_margin_top = 3 if pressed else 2
	s.content_margin_bottom = 3 if pressed else 4
	return s


static func build() -> Theme:
	var t := Theme.new()
	t.default_font = Art.font()
	t.default_font_size = 11

	var panel := _sb("panel", 4, [6, 5, 6, 5])
	t.set_stylebox("panel", "PanelContainer", panel)
	t.set_stylebox("panel", "Panel", panel)
	t.set_type_variation("Inset", "PanelContainer")
	t.set_stylebox("panel", "Inset", _sb("panel_inset", 4, [4, 2, 4, 2]))

	# labels
	t.set_color("font_color", "Label", Art.PAPER)
	t.set_color("font_shadow_color", "Label", Art.INK)
	t.set_constant("shadow_offset_x", "Label", 1)
	t.set_constant("shadow_offset_y", "Label", 1)
	t.set_constant("line_spacing", "Label", 0)
	for v in [["Muted", Art.MUTED], ["Gold", Art.GOLD], ["Money", Art.MONEY], ["Red", Art.RED]]:
		t.set_type_variation(v[0], "Label")
		t.set_color("font_color", v[0], v[1])

	# yellow action buttons
	t.set_stylebox("normal", "Button", _btn("btn_normal"))
	t.set_stylebox("hover", "Button", _btn("btn_hover"))
	t.set_stylebox("pressed", "Button", _btn("btn_pressed", true))
	t.set_stylebox("hover_pressed", "Button", _btn("btn_pressed", true))
	t.set_stylebox("disabled", "Button", _btn("btn_disabled"))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
		t.set_color(c, "Button", Art.INK)
	t.set_color("font_disabled_color", "Button", Color("#1e1e2c"))
	t.set_constant("h_separation", "Button", 3)

	# navy secondary / tab buttons
	t.set_type_variation("Tab", "Button")
	t.set_stylebox("normal", "Tab", _btn("tab_normal"))
	t.set_stylebox("hover", "Tab", _btn("tab_hover"))
	t.set_stylebox("pressed", "Tab", _btn("tab_active", true))
	t.set_stylebox("hover_pressed", "Tab", _btn("tab_active", true))
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
		t.set_color(c, "Tab", Art.PAPER)

	# progress bars
	var bg := _sb("bar_frame", 2, [0, 0, 0, 0])
	t.set_stylebox("background", "ProgressBar", bg)
	t.set_stylebox("fill", "ProgressBar", _fill("bar_fill_green"))
	t.set_constant("outline_size", "ProgressBar", 0)
	for v in [["BarYellow", "bar_fill_yellow"], ["BarBlue", "bar_fill_blue"], ["BarRed", "bar_fill_red"]]:
		t.set_type_variation(v[0], "ProgressBar")
		t.set_stylebox("fill", v[0], _fill(v[1]))

	# slider
	var track := _sb("slider_track", 2, [0, 2, 0, 2])
	t.set_stylebox("slider", "HSlider", track)
	var area := _fill("bar_fill_yellow")
	area.content_margin_top = 2
	area.content_margin_bottom = 2
	t.set_stylebox("grabber_area", "HSlider", area)
	t.set_stylebox("grabber_area_highlight", "HSlider", area)
	t.set_icon("grabber", "HSlider", Art.ui("slider_grabber"))
	t.set_icon("grabber_highlight", "HSlider", Art.ui("slider_grabber_hl"))
	t.set_stylebox("focus", "HSlider", StyleBoxEmpty.new())

	# thin scrollbar
	var sb_bg := StyleBoxFlat.new()
	sb_bg.bg_color = Color("#1f2347")
	sb_bg.content_margin_left = 2
	sb_bg.content_margin_right = 2
	var sb_grab := StyleBoxFlat.new()
	sb_grab.bg_color = Color("#43579c")
	var sb_grab_hl := StyleBoxFlat.new()
	sb_grab_hl.bg_color = Color("#6a84c8")
	t.set_stylebox("scroll", "VScrollBar", sb_bg)
	t.set_stylebox("grabber", "VScrollBar", sb_grab)
	t.set_stylebox("grabber_highlight", "VScrollBar", sb_grab_hl)
	t.set_stylebox("grabber_pressed", "VScrollBar", sb_grab_hl)
	return t


static func _fill(name: String) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = Art.ui(name)
	s.texture_margin_top = 1
	s.texture_margin_bottom = 1
	s.content_margin_left = 0
	s.content_margin_right = 0
	return s
