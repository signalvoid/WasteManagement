extends CanvasLayer

@onready var tip_label = $VBoxContainer/TipLabel
@onready var loading_label = $VBoxContainer/LoadingLabel


@export var tips: Array[String] = [
	"Tip: Don’t panic when things fly out the wall.",
	"Fun fact: You’re already dead, remember?",
	"Pro move: Fire is usually the answer.",
	"Hint: Not everything is trash. Think before you toss."
]

var tip_index := 0
var tip_timer := 0.0
var tip_interval := 4.0

var min_load_time := 3.0 
var time_spent := 0.0      
var loading_done := false # New: Tracks if the scene is ready to be swapped

var game_scene_path: String

func start_loading(path: String):
	game_scene_path = path
	ResourceLoader.load_threaded_request(game_scene_path)
	set_process(true)
	tip_label.text = tips[0]

func _process(delta):
	time_spent += delta
	
	# Cycle tips
	tip_timer += delta
	if tip_timer >= tip_interval:
		tip_index = (tip_index + 1) % tips.size()
		tip_label.text = tips[tip_index]
		tip_timer = 0.0

	# Only check loading if we aren't already "done"
	if not loading_done:
		var progress = []
		var status = ResourceLoader.load_threaded_get_status(game_scene_path, progress)
		
		loading_label.text = "Loading: " + str(floor(progress[0] * 100)) + "%"

		if status == ResourceLoader.THREAD_LOAD_LOADED and time_spent >= min_load_time:
			loading_done = true
			loading_label.text = "Press any key to continue..."
			
		elif status == ResourceLoader.THREAD_LOAD_FAILED:
			print("Error: Loading failed")
			set_process(false)
			
	if loading_done:
		# Makes the text fade in and out using a sine wave
		var raw_sin = sin(Time.get_ticks_msec() * 0.002)
	
		# This formula: (sin + 1) / 2 * (max - min) + min
		# For a subtle 0.7 to 1.0 pulse:
		var pulse = ((raw_sin + 1.0) / 2.0) * 0.3 + 0.4
		loading_label.modulate.a = pulse

# This function runs whenever the player presses a key or clicks
func _input(event):
	# If loading is finished and the player presses a key or mouse button
	if loading_done and (event is InputEventKey):
		if event.is_pressed():
			transition_to_game()

func transition_to_game():
	var new_scene_resource = ResourceLoader.load_threaded_get(game_scene_path)
	var new_scene = new_scene_resource.instantiate()
	
	get_tree().root.add_child(new_scene)
	get_tree().current_scene = new_scene
	
	set_process(false)
	queue_free()
