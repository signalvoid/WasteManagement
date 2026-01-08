extends Node

var burned_count := 0
var saved_count := 0

func record_burn():
	burned_count += 1

func record_save():
	saved_count += 1

func get_player_type() -> String:
	# Calculate how "balanced" they are
	var total = burned_count + saved_count
	if total == 0: return "neutral"
	
	# If they are within 10% of a 50/50 split, they are "neutral/mediocre"
	var diff = abs(burned_count - saved_count)
	if diff <= (total * 0.1): 
		return "neutral"
		
	return "burner" if burned_count > saved_count else "saver"
