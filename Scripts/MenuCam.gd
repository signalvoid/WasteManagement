extends Camera3D

var time = 0.0
var base_rotation = Vector3(deg_to_rad(7.5), deg_to_rad(229.5), 0)

func _ready():
	# Set your exact starting transform
	position = Vector3(-3.96, 0.64, -4.045)
	rotation = base_rotation

func _process(delta):
	time += delta
	
	# Very subtle breathing motion
	var breath_x = sin(time * 0.5) * 0.03  # Slow vertical breathing
	var breath_y = sin(time * 0.7) * 0.02  # Slower horizontal drift
	
	rotation = base_rotation + Vector3(breath_x, breath_y, 0)
