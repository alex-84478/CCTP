extends Control

var chord_diagrams = {
	"C Major": preload("res://Assets/Chord Diagrams/C.png"),
	"G Major": preload("res://Assets/Chord Diagrams/G.png"),
	"D Major": preload("res://Assets/Chord Diagrams/D.png"),
	"A Minor": preload("res://Assets/Chord Diagrams/Am.png"),
	"E Minor": preload("res://Assets/Chord Diagrams/Em.png"),
	"F Major": preload("res://Assets/Chord Diagrams/F.png"),
	"A Major": preload("res://Assets/Chord Diagrams/A.png")
}

var chord_names = [
	"C Major",
	"G Major",
	"D Major",
	"A Minor",
	"E Minor",
	"F Major",
	"A Major"
]

var current_chord: String
var current_answers = []
var question_answered: bool = false
var xp_popup_position: Vector2

@onready var menu_button = $Background/MenuButton
@onready var question_label = $Background/QuestionLabel
@onready var chord_diagram = $Background/ChordDiagram
@onready var feedback_label = $Background/FeedbackLabel
@onready var xp_popup = $Background/XPPopup

@onready var answer_1 = $Background/AnswerContainer/Answer1
@onready var answer_2 = $Background/AnswerContainer/Answer2
@onready var answer_3 = $Background/AnswerContainer/Answer3
@onready var answer_4 = $Background/AnswerContainer/Answer4

@onready var answer_1_text = $Background/AnswerContainer/Answer1/RichTextLabel
@onready var answer_2_text = $Background/AnswerContainer/Answer2/RichTextLabel
@onready var answer_3_text = $Background/AnswerContainer/Answer3/RichTextLabel
@onready var answer_4_text = $Background/AnswerContainer/Answer4/RichTextLabel

@onready var level_text = $Background/XPContainer/VBoxContainer/LevelText
@onready var xp_bar = $Background/XPContainer/VBoxContainer/XPBar
@onready var xp_text = $Background/XPContainer/VBoxContainer/XPText

func _ready():
	xp_popup_position = xp_popup.position
	xp_popup.visible = false

	menu_button.pressed.connect(open_practise_hub)
	answer_1.pressed.connect(func(): check_answer(0))
	answer_2.pressed.connect(func(): check_answer(1))
	answer_3.pressed.connect(func(): check_answer(2))
	answer_4.pressed.connect(func(): check_answer(3))

	update_xp_ui()
	new_question()

func new_question():
	question_answered = false
	feedback_label.text = ""
	question_label.text = "Which chord is shown?"

	current_chord = chord_names.pick_random()
	chord_diagram.texture = chord_diagrams[current_chord]

	var answers = chord_names.duplicate()
	answers.erase(current_chord)
	answers.shuffle()

	current_answers = [
		current_chord,
		answers[0],
		answers[1],
		answers[2]
	]

	current_answers.shuffle()

	answer_1_text.text = current_answers[0]
	answer_2_text.text = current_answers[1]
	answer_3_text.text = current_answers[2]
	answer_4_text.text = current_answers[3]

func check_answer(answer_index: int):
	if question_answered:
		return

	var selected_answer = current_answers[answer_index]

	if selected_answer == current_chord:
		question_answered = true
		feedback_label.text = "Correct! This is " + current_chord + "."

		PlayerData.add_quiz_correct()
		PlayerData.add_xp(15)
		update_xp_ui()

		await show_xp_popup("+15 XP")
		await get_tree().create_timer(0.5).timeout

		new_question()
	else:
		feedback_label.text = "Not quite. Look at the finger placement and try again."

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
