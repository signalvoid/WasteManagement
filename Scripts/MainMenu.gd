# MainMenu.gd
extends Control

@export var loading_scene_packed : PackedScene # Use PackedScene, not Node
@export var actual_game_path : String = "res://Scenes/MainWorld.tscn" # Use String for the path
@export var settings : Control
@onready var label = $ScrollContainer/VBoxContainer2/Label3

const CHANGELOG_TEXT = "- Added More Objects
- Added More SFX
- Improved Menus
- Added A Settings Menu
- Changed Dialogue
- Added A Changelog
- New And Improved Loading Screen
- Special Thanks!
- Fixed Movement Bug"

func _ready():
	# Ensure settings are hidden when the game starts
	if settings:
		settings.hide()

	label.text = CHANGELOG_TEXT
	
	# Make sure the mouse is visible for the menu
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

# Connected to startButton.pressed
func _on_start_button_pressed() -> void:
	if not loading_scene_packed:
		print("Error: No loading scene (PackedScene) assigned in Inspector!")
		return
		
	# 1. Create the loading screen instance
	var loading_instance = loading_scene_packed.instantiate()
	
	# 2. Add it to the Root of the tree so it's independent of the menu
	get_tree().root.add_child(loading_instance)
	
	# 3. Tell the loading screen which path to load
	loading_instance.start_loading(actual_game_path)
	
	# 4. Delete the Main Menu
	queue_free()

# Connected to optionsButton.pressed
func _on_options_button_pressed() -> void:
	settings.show()
	# Hide the main buttons so they don't overlap if settings is transparent
	$VBoxContainer.hide() 

# Connected to quitButton.pressed
func _on_quit_button_pressed() -> void:
	get_tree().quit()

# Connect this to the 'closed' signal we talked about earlier
func _on_settings_closed():
	$VBoxContainer.show()

# Your Popup Logic
func _on_endless_button_pressed() -> void:
	$Sprite2D.show()
	$AnimationPlayer.play("Popup")

func _on_ok_button_pressed() -> void:
	$AnimationPlayer.play_backwards("Popup")
