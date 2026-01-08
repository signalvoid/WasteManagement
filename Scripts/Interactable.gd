# interactable.gd
extends Node3D # Or StaticBody3D/RigidBody3D depending on the object
class_name Interactable

@export var interact_frame : int = 4 # The frame index on the main sheet
@export var interact_text: String = "Interact"

func interact():
	# This is a 'virtual' function - children will override this
	pass
