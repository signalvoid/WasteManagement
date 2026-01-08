extends Control

signal dialogue_group_finished(id)

@export_group("Settings")
@export var typing_speed := 0.035
@export var punctuation_pause := 0.2

@onready var dialogue_label := $Panel/MarginContainer/DialogueLabel
@onready var continue_hint := $ContinueHint

var current_queue: Array = []
var is_typing := false
var player: CharacterBody3D = null
var current_group_id: String = ""

# Michael Scott-style Corporate Purgatory lines
var dialogue_lines = {
	"intro": [
		"Rise and shine! Or don't. I'm not the sleep police. But I am the boss. Which is like a police officer... of fun.",
		"Time is a flat circle. I read that on a coaster. And you, my friend, are right in the middle of it.",
		"Chute for the good stuff, fire for the trash. It’s like basketball, but with more legal liability.",
		"Don’t think too hard. I once thought for three hours straight and smelled smoke. Not a joke."
	],
	"fire_success": [
		"Boom! Roasted! Literally. That was great disposal technique.",
		"The Manager—me—is watching. And I like what I see. Mostly the reflection in the glass, but you're okay too."
	],
	"first_mistake": [
		"Whoops. That wasn’t filth. My mistake. Or yours. Let's call it a 'growth opportunity.'",
		"Accuracy is your only shield. Or coffee. I’ve had four espressos. I can see through time."
	],
	"boss_returns_neutral": [
		"You’re remarkably average. I love it. Maintain that mediocre streak. It’s very... stable.",
		"Someone left a memo that said 'Good luck.' I wrote that. It’s the highest honor I can bestow."
	],
	"mid_shift_burner": [
		"The flames are hot, the air is heavy. Like a sauna, but for garbage. Don't think about it.",
		"Your hands smell like paperwork and regret. That is the scent of a professional."
	],
	"mid_shift_saver": [
		"You're saving everything? Bold. It’s like you’re a hero, but without the spandex.",
		"You’ve reached the midpoint. Mediocrity achieved. I’m thinking of getting us a pizza. Maybe."
	],
	"mid_shift_neutral": [
		"A bit of fire, a bit of mercy. You’re indecisive. I like that. It means you're hard to profile.",
		"The conveyor belt is judging you silently. It told me your work ethic is 'adequate.'"
	],
	"round_comment": [
		"Five more items? Can you keep your apathy in check? I believe in you.",
		"The office fan is spinning. That’s actually the most excitement we're allowed today.",
		"I heard laughter in the break room. Turns out it was just the fluorescent lights. Classic prank.",
		"Somebody put a motivational poster upside down. I’m not even mad. That’s art."
	],
	"late_shift": [
		"The printer jammed again. It’s definitely a personal vendetta against you.",
		"I just noticed all the dates on the calendar are April 1st. Pranked! By the universe!",
		"You’re still alive. That counts for something. Probably a bonus, but I spent the budget on this tie."
	],
	"ending_burn": [
		"Shift complete. Total devastation. You’re the perfect employee: no questions... just ashes.",
		"The flames flicker. They’re indifferent. You’re indifferent. It’s beautiful. Like a poem by a robot."
	],
	"ending_save": [
		"Congratulations. You’ve scrubbed the record clean. You're a regular Mother Teresa of... whatever this stuff is.",
		"I'm applauding quietly. You can't hear it because of the 'ambient dread' setting on the AC."
	],
	"ending_mixed": [
		"Purgatory thanks you. You’re exactly mediocre enough to survive. See you tomorrow.",
		"And the day after... and the day after... endlessly. God, I love job security."
	]
}

func _ready():
	hide()
	dialogue_label.bbcode_enabled = true
	await get_tree().process_frame
	player = get_tree().get_first_node_in_group("Player")
	play_group("intro")

func play_group(id: String):
	is_typing = false 
	current_group_id = id
	current_queue.clear()
	
	if dialogue_lines.has(id):
		for text in dialogue_lines[id]:
			current_queue.append(text)
		
		show()
		start_next_line_in_queue()
	else:
		push_warning("Dialogue group not found: " + id)
		hide()

func start_next_line_in_queue():
	if current_queue.is_empty():
		end_dialogue()
		return
		
	var current_text = current_queue.pop_front()
	
	if player: player.can_move = false
	is_typing = true
	continue_hint.hide()
	
	dialogue_label.text = "[center][wave amp=20.0 freq=5.0]%s[/wave][/center]" % current_text
	dialogue_label.visible_characters = 0
	
	for i in range(current_text.length()):
		if not is_typing: break
		dialogue_label.visible_characters += 1
		var current_char = current_text[i]
		
		var wait = typing_speed
		if current_char in [".", "!", "?", "…"]: wait = punctuation_pause * 2
		elif current_char == ",": wait = punctuation_pause
		await get_tree().create_timer(wait).timeout
		
	is_typing = false
	dialogue_label.visible_characters = -1
	continue_hint.show()

func _input(event):
	if event.is_action_pressed("skipDialogue") or event.is_action_pressed("ui_accept"):
		if is_typing:
			is_typing = false
		elif visible and not current_queue.is_empty():
			start_next_line_in_queue()
		elif visible:
			end_dialogue()

func end_dialogue():
	if player: player.can_move = true
	hide()
	dialogue_group_finished.emit(current_group_id)
