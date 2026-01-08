extends Area3D

signal item_processed(action: String)
@export var smoke_scene: PackedScene 

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body.has_method("is_trash"):
		if body.is_newly_spawned: return
		
		var spawn_pos = body.global_position
		body.queue_free()
		spawn_smoke_at(spawn_pos)
		
		# Only emit the signal. The ShiftManager will tell GameState.
		item_processed.emit("burn")

func spawn_smoke_at(pos: Vector3):
	if not smoke_scene: return
	var smoke = smoke_scene.instantiate()
	get_tree().current_scene.add_child(smoke)
	smoke.global_position = pos + Vector3.UP * 0.5
	if smoke is GPUParticles3D or smoke is CPUParticles3D:
		smoke.emitting = true
		smoke.finished.connect(smoke.queue_free)
