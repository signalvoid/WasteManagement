# DialogueLine.gd
extends Resource
class_name DialogueLine

@export var group_id: String = "intro" # e.g., "intro", "fire_success", "tutorial_end"
@export_multiline var text: String = ""
@export var voice_clip: AudioStream
