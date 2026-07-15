extends Control

var progressions = [
	{
		"key": "C MAJOR",
		"chords": ["C", "G", "Am", "F"],
		"numbers": "I - V - vi - IV"
	},
	{
		"key": "G MAJOR",
		"chords": ["G", "D", "Em", "C"],
		"numbers": "I - V - vi - IV"
	},
	{
		"key": "A MINOR",
		"chords": ["Am", "F", "C", "G"],
		"numbers": "i - VI - III - VII"
	}
]

var chord_options = [
	"C",
	"G",
	"D",
	"Am",
	"Em",
	"F",
	"A"
]

var current_progression: int = 0
var completed_progressions = []
var xp_popup_position: Vector2

@onready var menu_button = $Background/MenuButton
@onready var title_label = $Background/TitleLabel
@onready var feedback_label = $Background/FeedbackLabel
@onready var key_label = $Background/HBoxContainer/KeyLabel
@onready var progression_label = $Background/HBoxContainer/ProgressionLabel
@onready var check_button = $Background/CheckButton
@onready var xp_popup = $Background/XPPopup

@onready var option_1 = $Background/HBoxContainer2/OptionButton1
@onready var option_2 = $Background/HBoxContainer2/OptionButton2
@onready var option_3 = $Background/HBoxContainer2/OptionButton3
@onready var option_4 = $Background/HBoxContainer2/OptionButton4

@onready var level_text = $Background/XPContainer/VBoxContainer/LevelText
@onready var xp_bar = $Background/XPContainer/VBoxContainer/XPBar
@onready var xp_text = $Background/XPContainer/VBoxContainer/XPText

func _ready():
	title_label.text = "CHORD PROGRESSION PRACTISE"

	xp_popup_position = xp_popup.position
	xp_popup.visible = false

	menu_button.pressed.connect(open_practise_hub)
	check_button.pressed.connect(check_progression)

	setup_option_buttons()
	update_xp_ui()
	load_progression()

func setup_option_buttons():
	var option_buttons = [
		option_1,
		option_2,
		option_3,
		option_4
	]

	for option_button in option_buttons:
		option_button.clear()

		for chord in chord_options:
			option_button.add_item(chord)

func load_progression():
	var progression = progressions[current_progression]

	key_label.text = "KEY - " + progression["key"]
	progression_label.text = progression["numbers"]
	feedback_label.text = "Choose the correct chords for this progression."

	option_1.select(0)
	option_2.select(0)
	option_3.select(0)
	option_4.select(0)

func check_progression():
	var progression = progressions[current_progression]
	var correct_chords = progression["chords"]

	var selected_chords = [
		option_1.get_item_text(option_1.selected),
		option_2.get_item_text(option_2.selected),
		option_3.get_item_text(option_3.selected),
		option_4.get_item_text(option_4.selected)
	]

	if selected_chords == correct_chords:
		feedback_label.text = "Correct! Progression complete."

		if not completed_progressions.has(current_progression):
			completed_progressions.append(current_progression)

			PlayerData.complete_progression(current_progression)
			PlayerData.add_xp(30)
			update_xp_ui()

			await show_xp_popup("+30 XP")

		await get_tree().create_timer(0.5).timeout

		current_progression += 1

		if current_progression >= progressions.size():
			current_progression = 0

		load_progression()
	else:
		feedback_label.text = "Not quite. Check the chord order and try again."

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

func open_practise_hub():
	get_tree().change_scene_to_file("res://Practise_Hub.tscn")
