# Settings.gd
extends Panel

@export var audio_panel : Panel
@export var graphics_panel : Panel
signal closed # Add this at the top

func _ready():
	hide() # Start hidden
	show_panel("audio")

func show_panel(panel_name: String):
	audio_panel.visible = (panel_name == "audio")
	graphics_panel.visible = (panel_name == "graphics")

func _on_audio_button_pressed(): show_panel("audio")
func _on_video_pressed(): show_panel("graphics")

func _on_resolution_item_selected(index: int):
	var sizes = [Vector2i(640, 480), Vector2i(800, 600), Vector2i(1024, 768), Vector2i(1440, 1080)]
	DisplayServer.window_set_size(sizes[index])
	ConfigManager.set_val("Video", "res_index", index)
	# Center window logic
	var screen = DisplayServer.window_get_current_screen()
	var screen_rect = DisplayServer.screen_get_usable_rect(screen)
	DisplayServer.window_set_position(screen_rect.size / 2 - sizes[index] / 2)

func _on_fullscreen_toggled(toggled_on: bool):
	var mode = DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN if toggled_on else DisplayServer.WINDOW_MODE_WINDOWED
	DisplayServer.window_set_mode(mode)
	ConfigManager.set_val("Video", "fullscreen", toggled_on)

func _on_back_pressed():
	hide()
	closed.emit() # Tell the parent we are done
