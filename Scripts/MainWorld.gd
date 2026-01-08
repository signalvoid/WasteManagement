extends Node3D

@onready var dialogue_ui = $Control

@export_group("Disposal Units")
@export var fire : Area3D
@export var chute_collector : Area3D 

@export_group("Spawners")
@export var spawner_pipe : Node3D # This is what your button calls
@export var tutorial_box : PackedScene
@export var player: CharacterBody3D = null

@onready var itemslabel : Label3D = $Label3D

const MAX_ITEMS := 10
var processed_items := 0
var shift_active := false

func _ready():
	await get_tree().process_frame
	
	fire.item_processed.connect(_on_item_processed.bind("burn"))
	chute_collector.item_processed.connect(_on_item_processed.bind("save"))
	
	if dialogue_ui:
		dialogue_ui.dialogue_group_finished.connect(_on_dialogue_finished)
		dialogue_ui.play_group("intro")

func _on_dialogue_finished(id: String) -> void:
	# After the intro is done, we allow the player to start pressing the button
	if id == "intro":
		shift_active = true
		# We drop the first one automatically so they know what to do
		spawner_pipe.spawn_item(tutorial_box)

func _on_item_processed(action: String) -> void:
	# Don't count items processed before the game officially starts
	if not shift_active and processed_items == 0:
		return

	processed_items += 1
	itemslabel.text = "Items Processed\n" + str(processed_items) + " / " + str(MAX_ITEMS)

	# Update Global Stats
	if action == "burn":
		GameState.record_burn()
	else:
		GameState.record_save()

	# Check if we need to play a line
	_check_shift_progress(action)

func _check_shift_progress(last_action: String):
	var player_type = GameState.get_player_type() 

	# 1. First Item Feedback
	if processed_items == 1:
		if last_action == "burn":
			dialogue_ui.play_group("fire_success")
		else:
			dialogue_ui.play_group("first_mistake")
	
	# 2. Milestones (These will pop up while the player is working)
	elif processed_items == 10:
		dialogue_ui.play_group("boss_returns_neutral")
	
	elif processed_items == 30:
		dialogue_ui.play_group("mid_shift_" + player_type)
	
	elif processed_items == 50:
		dialogue_ui.play_group("late_shift")

	# 3. THE TRIGGER: When you hit 60
	elif processed_items >= MAX_ITEMS:
		_trigger_ending()

func _trigger_ending():
	shift_active = false # Disables game logic
	
	var player_type = GameState.get_player_type()
	var ending_id : String
	
	match player_type:
		"burner":
			ending_id = "ending_burn"
		"saver":
			ending_id = "ending_save"
		_:
			ending_id = "ending_mixed"
	
	# 1. Start the dialogue
	dialogue_ui.play_group(ending_id)
	
	# 2. Wait for the dialogue script to finish ALL lines in that group
	# This waits specifically for the signal you defined in your dialogue script
	await dialogue_ui.dialogue_group_finished
	# Re-enable movement for the final 15 seconds
	if player: player.can_move = true
	# 3. Dialogue is over! Now wait 15 seconds for the player to soak it in
	# Maybe add a "Thanks for playing" label here?
	await get_tree().create_timer(15.0).timeout

	
	# 4. Return to the Main Menu
	get_tree().change_scene_to_file("res://MainMenu.tscn")
