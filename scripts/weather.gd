extends Node2D
## Pixel-crisp weather over the range: rain streaks, snowflakes, falling leaves.
## Particles are plain arrays drawn in _draw() at whole-pixel positions, so they match
## the art (no blurry particle textures). Everything leans with Game.wind.

const W := 640.0
const H := 200.0
const MAX := 600

var rain := 0.0      ## 0..1 current rain intensity
var snow := 0.0      ## 0..1 current snowfall
var leaves := 0.0    ## 0..1 falling leaves
var _p: Array[Vector4] = []   ## x, y, vx/vy seed, kind (0 rain, 1 snow, 2 leaf)
var _acc := [0.0, 0.0, 0.0]

const RAIN_COL := Color(0.78, 0.86, 0.98, 0.7)
const SNOW_COL := Color(1.0, 1.0, 1.0, 0.95)
const SNOW_FAR := Color(0.86, 0.9, 1.0, 0.8)
const LEAF_COLS := [Color("#d46a2a"), Color("#e8a23c"), Color("#9c3f22"), Color("#f4cf6a")]


func _process(delta: float) -> void:
	var w := Game.wind
	# spawn: rate per second by kind
	var rates := [rain * 380.0, snow * 140.0, leaves * 16.0]
	for k in 3:
		_acc[k] += rates[k] * delta
		while _acc[k] >= 1.0 and _p.size() < MAX:
			_acc[k] -= 1.0
			var x := randf_range(-60.0, W + 60.0)
			_p.append(Vector4(x, randf_range(-20.0, -2.0), randf(), k))
		_acc[k] = minf(_acc[k], 3.0)
	# move
	var keep: Array[Vector4] = []
	for p in _p:
		var k := int(p.w)
		var spd: float
		var drift: float
		match k:
			0:  # rain: fast, slanted by wind
				spd = 230.0 + p.z * 80.0
				drift = w * 9.0
			1:  # snow: slow, wobbly, carried far by wind
				spd = 14.0 + p.z * 16.0
				drift = w * 3.5 + sin(p.y * 0.08 + p.z * 6.0) * 10.0
			_:  # leaves: tumble and flutter
				spd = 18.0 + p.z * 12.0
				drift = w * 4.0 + sin(p.y * 0.12 + p.z * 9.0) * 22.0
		p.x += drift * delta
		p.y += spd * delta
		if p.y < H + 4.0 and p.x > -80.0 and p.x < W + 80.0:
			keep.append(p)
	_p = keep
	queue_redraw()


func _draw() -> void:
	var slant := clampf(Game.wind * 0.06, -1.5, 1.5)
	for p in _p:
		var x := roundf(p.x)
		var y := roundf(p.y)
		match int(p.w):
			0:
				var len := 3.0 + roundf(p.z * 2.0)
				draw_line(Vector2(x, y), Vector2(x + roundf(slant * len), y + len), RAIN_COL, 1.0)
			1:
				var big := p.z > 0.7
				draw_rect(Rect2(x, y, 2 if big else 1, 2 if big else 1), SNOW_COL if big else SNOW_FAR)
			_:
				var col: Color = LEAF_COLS[int(p.z * 97.0) % LEAF_COLS.size()]
				# leaves flutter between a 2x2 face and a thin edge-on sliver
				var phase := int(p.y * 0.25 + p.z * 10.0) % 3
				var sz: Vector2 = [Vector2(2, 2), Vector2(2, 1), Vector2(1, 2)][phase]
				draw_rect(Rect2(x, y, sz.x, sz.y), col)
