class_name Art
extends RefCounted
## Loads the generated sprite sheets (see tools/art) and builds SpriteFrames from manifest.json.

const INK := Color("#191426")
const PAPER := Color("#fbf4e2")
const GOLD := Color("#ffe27a")
const MONEY := Color("#8ee27a")
const MUTED := Color("#b2bccf")
const RED := Color("#f0604a")
const SKY := Color("#c3e6fb")

static var _manifest := {}
static var _font: Font


static func manifest() -> Dictionary:
	if _manifest.is_empty():
		var f := FileAccess.open("res://assets/sprites/manifest.json", FileAccess.READ)
		_manifest = JSON.parse_string(f.get_as_text())
	return _manifest


static func font() -> Font:
	if _font == null:
		_font = load("res://assets/fonts/range.fnt")
	return _font


static func frames(names: Array) -> SpriteFrames:
	var sf := SpriteFrames.new()
	for n in names:
		var m: Dictionary = manifest()[n]
		var tex: Texture2D = load(m.file)
		sf.add_animation(n)
		sf.set_animation_speed(n, m.fps)
		sf.set_animation_loop(n, m.loop)
		for i in int(m.frames):
			var at := AtlasTexture.new()
			at.atlas = tex
			at.region = Rect2(i * m.w, 0, m.w, m.h)
			sf.add_frame(n, at)
	return sf


static func sprite(name: String) -> Texture2D:
	return load("res://assets/sprites/%s.png" % name)


static func bg(name: String) -> Texture2D:
	return load("res://assets/bg/%s.png" % name)


static func ui(name: String) -> Texture2D:
	return load("res://assets/ui/%s.png" % name)


static func icon(name: String) -> Texture2D:
	return load("res://assets/icons/%s.png" % name)


## Pixel label with a 1px ink drop shadow.
static func label(text: String, color := PAPER, size := 11) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font())
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_shadow_color", INK)
	l.add_theme_constant_override("shadow_offset_x", 1)
	l.add_theme_constant_override("shadow_offset_y", 1)
	return l
