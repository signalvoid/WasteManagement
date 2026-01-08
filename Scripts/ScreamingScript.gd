extends AudioStreamPlayer3D

var time = 0.0

func _process(delta):
	time += delta
	# Randomly fluctuate the volume to simulate wind/fog shifting
	# This makes the scream fade in and out of the "audible" range
	var noise = sin(time * 0.5) * cos(time * 0.2)
	volume_db = -10.0 + (noise * 15.0) # Swings between -25dB and 5dB
