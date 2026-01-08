extends Node3D

@export var shoot_force := 3.0
@export var spawn_point : Marker3D
# A list of items to pick from when we want a random one
@export var random_pool : Array[PackedScene] = []

func spawn_item(item_to_spawn: PackedScene = null):	
	var scene = item_to_spawn
	if scene == null:
		if random_pool.is_empty(): return
		scene = random_pool.pick_random()

	var new_item = scene.instantiate() as RigidBody3D
	# Important: Add it to the scene tree BEFORE setting position
	get_tree().root.add_child(new_item)
	
	# 1. Start the item at the Marker3D's position
	new_item.global_position = spawn_point.global_position
	
	# 2. Randomize visual rotation so they don't look identical
	new_item.rotation = Vector3(randf(), randf(), randf()) * TAU

	# 3. Use the Marker's own forward direction (-Z is forward in Godot)
	# This way, you just rotate the Marker in the Editor to aim it!
	var shoot_direction = -spawn_point.global_transform.basis.z
	
	# 4. Add Random Spread (up, down, left, right)
	var spread = deg_to_rad(20.0)
	shoot_direction = shoot_direction.rotated(Vector3.UP, randf_range(-spread, spread))
	shoot_direction = shoot_direction.rotated(Vector3.RIGHT, randf_range(-spread, spread))
	
	# 5. Push the object!
	var force_variation = randf_range(0.8, 1.3) # Some shoot further than others
	new_item.apply_central_impulse(shoot_direction * shoot_force * force_variation)
	
	# 6. Add a random tumble
	var random_spin = Vector3(randf(), randf(), randf()).normalized() * 5.0
	new_item.apply_torque_impulse(random_spin)
