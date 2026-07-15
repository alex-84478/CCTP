extends Control

var current_string: int = 1
var pitch_offset: int = -5
var string_tuned: bool = false
var tutorial_finished: bool = false

var string_sounds = {
	1: preload("res://Assets/Sounds/sustained-low-e-acoustic-guitar_E.wav"),
	2: preload("res://Assets/Sounds/sustained-low-a-acoustic-guitar_A.wav"),
	3: preload("res://Assets/Sounds/sustained-middle-d-acoustic-guitar_D.wav"),
	4: preload("res://Assets/Sounds/sustained-middle-g-acoustic-guitar_G.wav"),
	5: preload("res://Assets/Sounds/middle-b-acoustic-guitar_B.wav"),
	6: preload("res://Assets/Sounds/sustained-high-e-acoustic-guitar_E.wav")
}

var string_names = {
	1: "LOW E",
	2: "A",
	3: "D",
	4: "G",
	5: "B",
	6: "HIGH E"
}

@onready var level_text = $Background/XPContainer/VBoxContainer/LevelText
@onready var xp_bar = $Background/XPContainer/VBoxContainer/XPBar
@onready var xp_text = $Background/XPContainer/VBoxContainer/XPText
@onready var menu_button = $Background/MenuButton
@onready var feedback_label = $Background/FeedbackLabel
@onready var xp_popup = $Background/XPPopup
@onready var audio_player = $AudioPlayer

@onready var string_6 = $Background/Strings/String6
@onready var string_5 = $Background/Strings/String5
@onready var string_4 = $Background/Strings/String4
@onready var string_3 = $Background/Strings/String3
@onready var string_2 = $Background/Strings/String2
@onready var string_1 = $Background/Strings/String1

var xp_popup_position: Vector2

func _ready():
	xp_popup_position = xp_popup.position
	xp_popup.visible = false

	menu_button.pressed.connect(open_main_menu)

	string_1.gui_input.connect(func(event): handle_string_input(event, 1))
	string_2.gui_input.connect(func(event): handle_string_input(event, 2))
	string_3.gui_input.connect(func(event): handle_string_input(event, 3))
	string_4.gui_input.connect(func(event): handle_string_input(event, 4))
	string_5.gui_input.connect(func(event): handle_string_input(event, 5))
	string_6.gui_input.connect(func(event): handle_string_input(event, 6))

	update_xp_ui()
	start_string()

func _input(event):
	if tutorial_finished:
		return

	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_1:
				select_string(1)
			KEY_2:
				select_string(2)
			KEY_3:
				select_string(3)
			KEY_4:
				select_string(4)
			KEY_5:
				select_string(5)
			KEY_6:
				select_string(6)

	if string_tuned:
		return

	if event.is_action_pressed("ui_up"):
		tighten_string()

	if event.is_action_pressed("ui_down"):
		loosen_string()

func handle_string_input(event: InputEvent, string_number: int):
	if event is InputEventMouseButton and event.pressed:
		select_string(string_number)

	if event is InputEventScreenTouch and event.pressed:
		select_string(string_number)

func select_string(string_number: int):
	if tutorial_finished:
		return

	if string_number != current_string:
		feedback_label.text = "Tune string " + str(current_string) + " - " + string_names[current_string] + " first."
		return

	play_string()
	update_feedback()
	animate_string(string_number)

func start_string():
	string_tuned = false
	pitch_offset = randi_range(-5, 5)

	if pitch_offset == 0:
		pitch_offset = -3

	play_string()
	update_feedback()

func play_string():
	audio_player.stop()
	audio_player.stream = string_sounds[current_string]
	audio_player.pitch_scale = 1.0 + (pitch_offset * 0.02)
	audio_player.play()

func tighten_string():
	pitch_offset += 1
	pitch_offset = clamp(pitch_offset, -5, 5)
	play_string()
	update_feedback()
	animate_string(current_string)

func loosen_string():
	pitch_offset -= 1
	pitch_offset = clamp(pitch_offset, -5, 5)
	play_string()
	update_feedback()
	animate_string(current_string)

func update_feedback():
	var note_name = string_names[current_string]

	if pitch_offset < 0:
		feedback_label.text = "STRING " + str(current_string) + " - " + note_name + "\nFLAT\nPress UP to tighten the string"
	elif pitch_offset > 0:
		feedback_label.text = "STRING " + str(current_string) + " - " + note_name + "\nSHARP\nPress DOWN to loosen the string"
	else:
		complete_string()

func complete_string():
	if string_tuned:
		return

	string_tuned = true

	feedback_label.text = "STRING " + str(current_string) + " - " + string_names[current_string] + "\nSTRING TUNED!"

	audio_player.pitch_scale = 1.0
	audio_player.stream = string_sounds[current_string]
	audio_player.play()

	PlayerData.mark_string_tuned()
	PlayerData.add_xp(20)
	update_xp_ui()

	await show_xp_popup("+20 XP")
	await get_tree().create_timer(0.5).timeout

	if current_string < 6:
		current_string += 1
		start_string()
	else:
		complete_tutorial()

func complete_tutorial():
	tutorial_finished = true

	PlayerData.add_xp(50)
	update_xp_ui()

	feedback_label.text = "GUITAR TUNED!\nYou tuned all six strings\nE A D G B E"

	await show_xp_popup("+50 XP")

func animate_string(string_number: int):
	var string_node

	match string_number:
		1:
			string_node = string_1
		2:
			string_node = string_2
		3:
			string_node = string_3
		4:
			string_node = string_4
		5:
			string_node = string_5
		6:
			string_node = string_6

	var original_position = string_node.position
	var tween = create_tween()

	tween.tween_property(string_node, "position", original_position - Vector2(0, 5), 0.04)
	tween.tween_property(string_node, "position", original_position + Vector2(0, 5), 0.04)
	tween.tween_property(string_node, "position", original_position, 0.04)

func update_xp_ui():
	level_text.text = PlayerData.player_name + " - Level " + str(PlayerData.level)
	xp_bar.max_value = PlayerData.xp_to_next
	xp_bar.value = PlayerData.xp
	xp_text.text = str(PlayerData.xp) + " / " + str(PlayerData.xp_to_next) + " XP"

func show_xp_popup(text: String):
	xp_popup.text = text
	xp_popup.position = xp_popup_position
	xp_popup.visible = true
	xp_popup.modulate.a = 1.0

	var tween = create_tween()

	tween.tween_property(xp_popup, "position", xp_popup_position + Vector2(0, -40), 0.5)
	tween.tween_interval(0.3)
	tween.tween_property(xp_popup, "modulate:a", 0.0, 0.3)

	await tween.finished

	xp_popup.visible = false
	xp_popup.position = xp_popup_position

func open_main_menu():
	get_tree().change_scene_to_file("res://Main_Menu.tscn")
