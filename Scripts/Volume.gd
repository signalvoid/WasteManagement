# VolumeSlider.gd
extends HSlider

@export var bus_name: String = "Master"
@onready var bus_index: int

func _ready():
	bus_index = AudioServer.get_bus_index(bus_name)
	# Load saved value or default to 0.8
	value = ConfigManager.get_val("Audio", bus_name, 0.5)
	AudioServer.set_bus_volume_db(bus_index, linear_to_db(value))
	value_changed.connect(_on_value_changed)

func _on_value_changed(new_value: float):
	AudioServer.set_bus_volume_db(bus_index, linear_to_db(new_value))
	ConfigManager.set_val("Audio", bus_name, new_value)
