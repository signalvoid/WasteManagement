extends CanvasLayer

@onready var main_pause_container = $VBoxContainer # The node holding Resume/Quit buttons
@export var settings_menu : Control

func _ready():
	settings_menu.closed.connect(_on_settings_closed)
	hide() # Hide menu when the game starts

func _input(event):
	if event.is_action_pressed("quit"): # Usually the 'Esc' key
		toggle_pause()

func toggle_pause():
	# Flip the pause state
	get_tree().paused = !get_tree().paused
	
	# Match the menu visibility to the pause state
	visible = get_tree().paused 
	
	if get_tree().paused:
		# Game is paused: Show the mouse so you can click buttons
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	else:
		# Game is active: Hide and lock the mouse for gameplay
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _on_button_pressed() -> void:
	toggle_pause()


func _on_button_3_pressed() -> void:
	get_tree().quit()


func _on_settings_button_pressed():
	main_pause_container.hide() # Hide Pause buttons
	settings_menu.show()        # Show Settings

func _on_settings_closed():
	main_pause_container.show() # Bring back Pause buttons
