extends AudioStreamPlayer3D

# Drag your .wav or .ogg files here in the Inspector
@export var playlist : Array[AudioStream] = []
@export var shuffle : bool = true

var current_track_index : int = 0

func _ready():
	if playlist.is_empty():
		print("Radio Error: No songs in the playlist!")
		return
	
	if shuffle:
		playlist.shuffle() # Mixes them up at the start
	
	play_next_song()

	# This signal fires automatically when a song finishes
	finished.connect(_on_song_finished)

func play_next_song():
	stream = playlist[current_track_index]
	play()
	print("Radio playing: ", stream.resource_path.get_file())
	
	# Prepare the index for the next time
	current_track_index += 1
	
	# If we hit the end of the list, loop back to the start
	if current_track_index >= playlist.size():
		current_track_index = 0
		if shuffle:
			playlist.shuffle() # Re-shuffle for variety

func _on_song_finished():
	# Small delay so it doesn't feel robotic, then play next
	await get_tree().create_timer(1.0).timeout
	play_next_song()
