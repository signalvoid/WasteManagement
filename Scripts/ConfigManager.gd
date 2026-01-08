# ConfigManager.gd
extends Node

const SAVE_PATH = "user://settings.cfg"
var config = ConfigFile.new()

func _ready():
	load_settings()

func set_val(section: String, key: String, value: Variant):
	config.set_value(section, key, value)
	config.save(SAVE_PATH)

func get_val(section: String, key: String, default: Variant):
	return config.get_value(section, key, default)

func load_settings():
	if config.load(SAVE_PATH) != OK: return
	
	# Apply Audio
	for bus in ["Master", "Music", "SFX", "Ambiance", "Dialogue"]:
		var vol = get_val("Audio", bus, 0.8)
		AudioServer.set_bus_volume_db(AudioServer.get_bus_index(bus), linear_to_db(vol))
	
	# Apply Video
	var fs = get_val("Video", "fullscreen", false)
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN if fs else DisplayServer.WINDOW_MODE_WINDOWED)
