extends Control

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

@onready var level_text = $Background/XPContainer/VBoxContainer/LevelText
@onready var xp_bar = $Background/XPContainer/VBoxContainer/XPBar
@onready var xp_text = $Background/XPContainer/VBoxContainer/XPText

func _ready():
	feedback_label.text = "Press keys 1-6 or tap a string to practise."
	xp_popup.visible = false

	menu_button.pressed.connect(open_practise_hub)

	string_1.gui_input.connect(func(event): handle_string_input(event, 1))
	string_2.gui_input.connect(func(event): handle_string_input(event, 2))
	string_3.gui_input.connect(func(event): handle_string_input(event, 3))
	string_4.gui_input.connect(func(event): handle_string_input(event, 4))
	string_5.gui_input.connect(func(event): handle_string_input(event, 5))
	string_6.gui_input.connect(func(event): handle_string_input(event, 6))

	update_xp_ui()

func _input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_1:
				play_string(1)
			KEY_2:
				play_string(2)
			KEY_3:
				play_string(3)
			KEY_4:
				play_string(4)
			KEY_5:
				play_string(5)
			KEY_6:
				play_string(6)

func handle_string_input(event: InputEvent, string_number: int):
	if event is InputEventMouseButton and event.pressed:
		play_string(string_number)

	if event is InputEventScreenTouch and event.pressed:
		play_string(string_number)

func play_string(string_number: int):
	audio_player.stop()
	audio_player.stream = string_sounds[string_number]
	audio_player.play()

	feedback_label.text = "String " + str(string_number) + " - " + string_names[string_number]

	animate_string(string_number)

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

	tween.tween_property(
		string_node,
		"position",
		original_position + Vector2(0, 5),
		0.04
	)

	tween.tween_property(
		string_node,
		"position",
		original_position - Vector2(0, 5),
		0.04
	)

	tween.tween_property(
		string_node,
		"position",
		original_position,
		0.04
	)

func update_xp_ui():
	level_text.text = PlayerData.player_name + " - Level " + str(PlayerData.level)
	xp_bar.max_value = PlayerData.xp_to_next
	xp_bar.value = PlayerData.xp
	xp_text.text = str(PlayerData.xp) + " / " + str(PlayerData.xp_to_next) + " XP"

func open_practise_hub():
	get_tree().change_scene_to_file("res://Practise_Hub.tscn")
