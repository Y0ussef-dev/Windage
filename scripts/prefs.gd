extends Node
## Player settings (separate from the save): volumes, fullscreen, screen shake.

const PATH := "user://settings.cfg"

var master := 0.8
var music := 0.4
var sfx := 0.8
var fullscreen := false
var shake := true


func _ready() -> void:
	for bus in ["Music", "SFX"]:
		if AudioServer.get_bus_index(bus) == -1:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
			AudioServer.set_bus_send(AudioServer.bus_count - 1, "Master")
	var cf := ConfigFile.new()
	if cf.load(PATH) == OK:
		master = cf.get_value("audio", "master", master)
		music = cf.get_value("audio", "music", music)
		sfx = cf.get_value("audio", "sfx", sfx)
		fullscreen = cf.get_value("video", "fullscreen", fullscreen)
		shake = cf.get_value("video", "shake", shake)
	apply()


func apply() -> void:
	_vol("Master", master)
	_vol("Music", music)
	_vol("SFX", sfx)
	if DisplayServer.get_name() != "headless":
		var want := DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
		if DisplayServer.window_get_mode() != want:
			DisplayServer.window_set_mode(want)


func _vol(bus: String, v: float) -> void:
	var i := AudioServer.get_bus_index(bus)
	AudioServer.set_bus_volume_db(i, linear_to_db(maxf(v, 0.0001)))
	AudioServer.set_bus_mute(i, v <= 0.001)


func save() -> void:
	var cf := ConfigFile.new()
	cf.set_value("audio", "master", master)
	cf.set_value("audio", "music", music)
	cf.set_value("audio", "sfx", sfx)
	cf.set_value("video", "fullscreen", fullscreen)
	cf.set_value("video", "shake", shake)
	cf.save(PATH)


func toggle_fullscreen() -> void:
	fullscreen = not fullscreen
	apply()
	save()
