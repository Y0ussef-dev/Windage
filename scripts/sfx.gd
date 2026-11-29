extends Node
## Pooled SFX player. Sounds that repeat constantly come in variants, get slight pitch
## variation, and are mixed quieter, so long sessions stay easy on the ears.

const NAMES := ["shot_1", "shot_2", "shot_3", "bolt", "hit_paper", "ding", "miss", "cash", "bullseye", "levelup",
	"click", "target_up", "target_fall", "buy", "gust", "shatter"]
## Sounds with several takes: play() picks one at random.
const VARIANTS := {"shot": ["shot_1", "shot_2", "shot_3"]}
## Per-sound trims in dB on top of the SFX bus (the frequent ones sit back in the mix).
const TRIM := {"shot": -3.0, "bolt": -4.0, "hit_paper": -2.0, "cash": -4.0, "ding": -3.0, "shatter": -2.0}
const POOL := 14

var _streams := {}
var _players: Array[AudioStreamPlayer] = []
var _next := 0
var volume_db := -4.0
var _last: AudioStreamPlayer
var _wind: AudioStreamPlayer
var _wind_level := 0.0
var _rain: AudioStreamPlayer
var _rain_level := 0.0
var _music: AudioStreamPlayer
var _music_name := ""
var _last_variant := {}


func _ready() -> void:
	for n in NAMES:
		_streams[n] = load("res://assets/sfx/%s.wav" % n)
	for i in POOL:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		_players.append(p)
	_music = AudioStreamPlayer.new()
	_music.bus = "Music"
	add_child(_music)
	# looping ambiences (loop points live in their .import settings); volume follows the weather
	_wind = _ambience("wind")
	_rain = _ambience("rain")


func _ambience(name: String) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.bus = "SFX"
	p.stream = load("res://assets/sfx/%s.wav" % name)
	p.volume_db = -60.0
	add_child(p)
	p.play()
	return p


## Looping background track with a short fade-in. name = file in assets/music.
func play_music(name: String, loop := true) -> void:
	if name == _music_name and _music.playing:
		return
	# looping is set in the .import file (uncompressed PCM, loop forward) - never patch
	# loop points at runtime: on compressed streams that reads past the data and screeches
	_music_name = name if loop else ""
	_music.stream = load("res://assets/music/%s.wav" % name)
	_music.volume_db = -30.0
	_music.play()
	create_tween().tween_property(_music, "volume_db", -6.0, 1.2)


## One-shot jingle that ducks the loop, then brings it back.
func jingle(name: String) -> void:
	var p := AudioStreamPlayer.new()
	p.bus = "Music"
	p.stream = load("res://assets/music/%s.wav" % name)
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)
	var tw := create_tween()
	tw.tween_property(_music, "volume_db", -30.0, 0.2)
	tw.tween_interval(p.stream.get_length())
	tw.tween_property(_music, "volume_db", -6.0, 1.5)


## 0..1 wind strength -> ambience volume (smoothed).
func set_wind(level: float) -> void:
	_wind_level = lerpf(_wind_level, clampf(level, 0.0, 1.0), 0.05)
	_wind.volume_db = linear_to_db(maxf(0.0001, 0.06 + _wind_level * 0.5)) + volume_db - 8.0
	_wind.pitch_scale = 0.85 + _wind_level * 0.3


## 0..1 rain intensity -> soft rain ambience.
func set_rain(level: float) -> void:
	_rain_level = lerpf(_rain_level, clampf(level, 0.0, 1.0), 0.05)
	_rain.volume_db = linear_to_db(maxf(0.0001, _rain_level * 0.5)) + volume_db - 6.0


func play(name: String, pitch_jitter := 0.06, vol := 0.0) -> void:
	var key := name
	if VARIANTS.has(name):
		# random take, never the same one twice in a row
		var opts: Array = VARIANTS[name]
		var pick: String = opts[randi() % opts.size()]
		if pick == _last_variant.get(name, "") and opts.size() > 1:
			pick = opts[(opts.find(pick) + 1) % opts.size()]
		_last_variant[name] = pick
		key = pick
	if not _streams.has(key):
		return
	var p := _players[_next]
	_next = (_next + 1) % POOL
	p.stream = _streams[key]
	p.pitch_scale = 1.0 + randf_range(-pitch_jitter, pitch_jitter)
	p.volume_db = volume_db + vol + float(TRIM.get(name, 0.0))
	p.play()
	_last = p


## Adjust the pitch of the sound that was just played (e.g. smaller steel rings higher).
func pitch_last(mult: float) -> void:
	if _last:
		_last.pitch_scale *= mult
