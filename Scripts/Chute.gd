extends Area3D

signal item_processed(action: String)

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body.has_method("is_trash"):
		if body.is_newly_spawned: return
		
		# Only emit signal.
		item_processed.emit("save")
		body.queue_free()
