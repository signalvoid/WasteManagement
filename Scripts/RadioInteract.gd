extends Interactable

@export var floating_label_scene: PackedScene


# Called when the node enters the scene tree for the first time.
func interact():
	show_label("Purgatory Only Plays Memphis Rap")

func show_label(text: String):
	var label = floating_label_scene.instantiate()
	label.text = text
	label.global_position = global_position + Vector3.UP * 0.4
	get_tree().current_scene.add_child(label)
