extends RigidBody3D
class_name trashItem

enum ItemType { FIRE, CHUTE }
@export var type: ItemType = ItemType.FIRE
@export var item_id: String = ""
@export var special_id : String = ""

@onready var smoke_scene: PackedScene = preload("res://Scenes/Smoke.tscn")


var is_newly_spawned: bool = true


func _ready():
	# Wait 0.5 seconds then allow collection
	await get_tree().create_timer(0.5).timeout
	is_newly_spawned = false

@export var interact_frame : int = 18 # The frame index on the main sheet
@export var interact_text: String = "Pick Up"



func interact(player):
	player.pick_up_trash(self)

func is_trash(): return true
