extends Label3D

@export var float_height := 0.6
@export var float_time := 0.6

var start_pos: Vector3
var t := 0.0

func _ready():
	start_pos = global_position

func _process(delta):
	t += delta
	var p = t / float_time
	
	# move up
	global_position = start_pos + Vector3.UP * ease(p, 1.5) * float_height
	
	# fade out
	modulate.a = 1.0 - p
	
	if p >= 1.0:
		queue_free()
