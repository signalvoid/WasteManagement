extends CharacterBody3D

@export var speed : float = 4.0
@export var sensitivity : float = 0.006

@export var cursor_sheet : Texture2D = preload("res://Textures/mainCursor-sheet.png")
@export var anim_speed : float = 8.0  # Frames per second
@export var anim_frames : int = 4     # How many frames are in the loop (0, 1, 2, 3)
var anim_time : float = 0.0
@export var reach_distance : float = 3.5

var step_timer: float = 0.0
@export var step_interval: float = 0.5 # seconds between steps, tweak for walking speed

@export var hold_distance := 1.8
@export var hold_force := 25.0
@export var throw_force := 6.5
var heldBody: trashItem = null

@export var shake_strength := 0.06
@export var shake_decay := 14.0

var shake_offset := Vector3.ZERO

@export var jitter_strength := 1.5 # pixels
@export var jitter_speed := 18.0

var base_pos: Vector2
var jitter_offset := Vector2.ZERO

# Add these at the top with your other exports
@export var hframes : int = 5 # Number of columns in your sheet
@export var vframes : int = 5 # Number of rows
@export var default_frame : int = 0   # Which frame to show

@onready var head = $Head
@onready var camera = $Head/Camera

@export_group("Crouch Settings")
@export var crouch_speed : float = 2.0
@export var crouch_height : float = -0.5 # How much lower the head goes
@export var crouch_transition_speed : float = 10.0

var base_head_y : float
var is_crouching : bool = false

@onready var interact_ray = $Head/Camera/InteractionRay
@onready var cursor_ui = $CanvasLayer/HUD/Cursor # Your TextureRect
@onready var labelUi = $CanvasLayer/HUD/Label # Your TextureRect

@export var footstep_player : AudioStreamPlayer3D
@export var footstep_sounds: Array[AudioStream] = []

var can_move: bool = true

func play_footstep():
	if footstep_sounds.size() == 0:
		return
	var sound = footstep_sounds[randi() % footstep_sounds.size()]
	footstep_player.stream = sound
	footstep_player.pitch_scale = 0.9 + randf() * 0.2
	footstep_player.play()

func _ready():
	base_head_y = head.position.y
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	interact_ray.target_position = Vector3(0, 0, -reach_distance)
	base_pos = cursor_ui.position


func _process(delta: float) -> void:
		_update_camera_shake(delta)
		_update_cursor_jitter(delta)
		
		anim_time += delta

func _update_cursor_jitter(delta):
	var target_jitter = Vector2(
		randf_range(-1.0, 1.0),
		randf_range(-1.0, 1.0)
	) * jitter_strength
	
	jitter_offset = jitter_offset.lerp(target_jitter, jitter_speed * delta)
	cursor_ui.position = base_pos + jitter_offset


func _update_camera_shake(delta):
	# smooth return to neutral
	shake_offset = shake_offset.lerp(Vector3.ZERO, shake_decay * delta)
	# apply rotation offset
	camera.rotation = camera.rotation + shake_offset


func _unhandled_input(event):
	# Handle Mouse Look
		
	if event.is_action_pressed("interact"): # Make sure "interact" is mapped to 'E' or 'LMB'
		_check_interaction()
	
	if event is InputEventMouseMotion:
		head.rotate_y(-event.relative.x * sensitivity)
		camera.rotation.x -= event.relative.y * sensitivity
		camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-85), deg_to_rad(85))

		

func _add_camera_shake():
	shake_offset += Vector3(
		randf_range(-1.0, 1.0),
		randf_range(-1.0, 1.0),
		0.0
	) * shake_strength


func _check_interaction():
	if heldBody:
		_throw_object()
		return
	
	if interact_ray.is_colliding():
		var collider = interact_ray.get_collider()
		
		if collider is RigidBody3D:
			_grab_object(collider)
		elif collider is Interactable:
			collider.interact()

func _grab_object(body: RigidBody3D):
	heldBody = body
	if heldBody.has_method("set_held"):
		heldBody.set_held(true) # Tell the item it's being held
	heldBody.linear_damp = 10.0
	heldBody.angular_damp = 10.0

func _throw_object():
	if heldBody.has_method("set_held"):
		heldBody.set_held(false)
	if not heldBody:
		return
	
	var dir = -camera.global_transform.basis.z
	heldBody.linear_velocity = Vector3.ZERO
	heldBody.apply_impulse(dir * throw_force)
	
	heldBody.linear_damp = 0.0
	heldBody.angular_damp = 0.0
	_add_camera_shake()
	heldBody = null


func _update_held_object(delta):
	var target_pos = camera.global_transform.origin + (-camera.global_transform.basis.z * hold_distance)

	var dir = target_pos - heldBody.global_transform.origin
	heldBody.apply_central_force(dir * hold_force)


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	if heldBody:
		_update_held_object(delta)
	
	if can_move:
		# --- CROUCH LOGIC ---
		is_crouching = Input.is_action_pressed("crouch")
		
		# Smoothly move head height
		var target_y = base_head_y + (crouch_height if is_crouching else 0.0)
		head.position.y = lerp(head.position.y, target_y, crouch_transition_speed * delta)
		
		# Adjust speed
		var current_speed = crouch_speed if is_crouching else speed
		
		var input_dir := Input.get_vector("moveLeft", "moveRight", "moveForward", "moveBackward")
		
		var forward = -head.global_transform.basis.z
		var right = head.global_transform.basis.x
		
		forward.y = 0
		right.y = 0
		forward = forward.normalized()
		right = right.normalized()

		var direction = (forward * -input_dir.y + right * input_dir.x)
	
		if direction:
			direction = direction.normalized() # Final normalization
			velocity.x = direction.x * current_speed
			velocity.z = direction.z * current_speed
			
			if is_on_floor():
				step_timer += delta
				# Slow down footsteps when crouching
				var current_interval = step_interval * 1.5 if is_crouching else step_interval
				if step_timer >= current_interval:
					play_footstep()
					step_timer = 0.0
		else:
			velocity.x = move_toward(velocity.x, 0, current_speed)
			velocity.z = move_toward(velocity.z, 0, current_speed)
			step_timer = 0.0
	
		move_and_slide()
	else:
		# Standard stopped logic
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)
		move_and_slide()
		step_timer = 0.0
	
	_update_cursor_visuals()
	


func _update_cursor_visuals():
	var collider = interact_ray.get_collider() if interact_ray.is_colliding() else null
	var target_frame : int
	
	if collider is Interactable:
		# Show the specific interaction frame
		target_frame = collider.interact_frame
		labelUi.text = collider.interact_text
		cursor_ui.scale = Vector2(1.2, 1.2)
	elif collider is trashItem:
		target_frame = collider.interact_frame
		labelUi.text = collider.interact_text
		cursor_ui.scale = Vector2(1.2, 1.2)
	else:
		# ANIMATE: Cycle through frames 0 to (anim_frames - 1)
		target_frame = int(anim_time * anim_speed) % anim_frames
		labelUi.text = ""
		cursor_ui.scale = Vector2(1.0, 1.0)

	_set_cursor_frame(target_frame)

func _set_cursor_frame(frame: int):
	# Calculate the size based on your 16x16 frames
	var w = 16 # Since you know they are 16x16
	var h = 16
	
	# Logic to find the X, Y on a 5-column grid
	var x = (frame % hframes) * w
	var y = (frame / hframes) * h
	
	var atlas : AtlasTexture
	if cursor_ui.texture is AtlasTexture:
		atlas = cursor_ui.texture
	else:
		atlas = AtlasTexture.new()
		atlas.atlas = cursor_sheet
		cursor_ui.texture = atlas
		
		# Ensure the TextureRect size matches a single frame
		cursor_ui.custom_minimum_size = Vector2(w, h)
		# Set pivot to center so scale and jitter look right
		cursor_ui.pivot_offset = Vector2(w / 2, h / 2)
	
	atlas.region = Rect2(x, y, w, h)
