extends Node2D
## The shooter as 4 stacked, frame-synced layers (body, rifle, arms, accessory) so any
## outfit / rifle skin / accessory combination works in every animation.
## Exposes play()/animation/animation_finished like an AnimatedSprite2D.

signal animation_finished

const ANIMS := ["idle", "fire", "bolt"]
## Empty rows above the head in the sprite sheets (room for tall hats); see tools/art/shooter.py.
const HEADROOM := 4

var animation := "shooter_idle"
var _layers: Array[AnimatedSprite2D] = []
var _cache := {}


func _ready() -> void:
	for i in 4:
		var a := AnimatedSprite2D.new()
		a.centered = false
		a.offset = Vector2(0, -HEADROOM)
		add_child(a)
		_layers.append(a)
	_layers[0].animation_finished.connect(func(): animation_finished.emit())
	apply_cosmetics()
	Game.cosmetics_changed.connect(apply_cosmetics)


## Builds (and caches) SpriteFrames whose animations are named idle/fire/bolt.
func _frames(prefix: String) -> SpriteFrames:
	if _cache.has(prefix):
		return _cache[prefix]
	var sf := SpriteFrames.new()
	var m := Art.manifest()
	for a in ANIMS:
		var key := "%s_%s" % [prefix, a]
		var d: Dictionary = m[key]
		var tex: Texture2D = load(d.file)
		sf.add_animation(a)
		sf.set_animation_speed(a, d.fps)
		sf.set_animation_loop(a, d.loop)
		for i in int(d.frames):
			var at := AtlasTexture.new()
			at.atlas = tex
			at.region = Rect2(i * d.w, 0, d.w, d.h)
			sf.add_frame(a, at)
	_cache[prefix] = sf
	return sf


func apply_cosmetics(outfit := "", rifle := "", acc := "") -> void:
	if outfit == "":
		outfit = Game.equipped.outfit
	if rifle == "":
		rifle = Game.equipped.rifle
	if acc == "":
		acc = Game.equipped.acc
	var o := outfit.trim_prefix("outfit_")
	var r := rifle.trim_prefix("rifle_")
	var a := acc.trim_prefix("acc_")
	var prefixes := ["body_" + o, "rifle_" + r, "arms_" + o, "" if a == "none" else "acc_" + a]
	var anim := _short(animation)
	var frame := _layers[0].frame
	for i in 4:
		var l := _layers[i]
		l.visible = prefixes[i] != ""
		if l.visible:
			l.sprite_frames = _frames(prefixes[i])
			l.play(anim)
			l.frame = frame


func _short(full: String) -> String:
	return full.trim_prefix("shooter_")


## Accepts both "shooter_fire" style names and bare "fire".
func play(anim: String) -> void:
	animation = anim if anim.begins_with("shooter_") else "shooter_" + anim
	var s := _short(animation)
	for l in _layers:
		if l.visible:
			l.play(s)
			l.frame = 0
