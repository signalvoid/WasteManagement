extends OmniLight3D

# Adjust these to taste
@export var flicker_speed : float = 0.15  # Higher = slower (time between flickers)
@export var base_energy : float = 1.2

var time_since_last_flicker : float = 0.0

func _process(delta):
	time_since_last_flicker += delta
	
	if time_since_last_flicker >= flicker_speed:
		time_since_last_flicker = 0.0
		
		# Decide the next "state" of the light
		var chance = randf()
		
		if chance > 0.9: 
			# Rare bright pop
			light_energy = base_energy * 2.0
		elif chance < 0.2:
			# Darker dip
			light_energy = base_energy * 0.4
		else:
			# Normal idle
			light_energy = base_energy + randf_range(-0.1, 0.1)
