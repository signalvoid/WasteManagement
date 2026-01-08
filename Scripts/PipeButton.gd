extends Interactable

# These variables are unique to the button
@export var pipe : Node3D 
var is_on: bool = false

@onready var button = $button_etx_red_12
var animation
@onready var click = $AudioStreamPlayer3D

func _ready() -> void:
	animation = button.find_child("AnimationPlayer")

# We "override" the interact function from the parent
func interact():
	animation.play("ButtonPress")
	click.play()
	pipe.spawn_item()
