extends Control

@onready var menu_button = $Background/MenuButton
@onready var chord_quiz_button = $Background/HBoxContainer/ChordQuizButton
@onready var progression_button = $Background/HBoxContainer/ProgressionButton
@onready var free_practise_button = $Background/HBoxContainer/FreePractiseButton

@onready var level_text = $Background/XPContainer/VBoxContainer/LevelText
@onready var xp_bar = $Background/XPContainer/VBoxContainer/XPBar
@onready var xp_text = $Background/XPContainer/VBoxContainer/XPText

func _ready():
	update_xp_ui()

	menu_button.pressed.connect(open_main_menu)
	chord_quiz_button.pressed.connect(open_chord_quiz)
	progression_button.pressed.connect(open_progressions)
	free_practise_button.pressed.connect(open_free_practise)

func update_xp_ui():
	level_text.text = PlayerData.player_name + " - Level " + str(PlayerData.level)
	xp_bar.max_value = PlayerData.xp_to_next
	xp_bar.value = PlayerData.xp
	xp_text.text = str(PlayerData.xp) + " / " + str(PlayerData.xp_to_next) + " XP"

func open_main_menu():
	get_tree().change_scene_to_file("res://Main_Menu.tscn")

func open_chord_quiz():
	get_tree().change_scene_to_file("res://Chord_Quiz.tscn")

func open_progressions():
	get_tree().change_scene_to_file("res://Practise_Menu.tscn")

func open_free_practise():
	get_tree().change_scene_to_file("res://Free_Practise.tscn")
