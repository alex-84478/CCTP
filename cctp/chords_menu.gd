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

var chord_instructions = {
	"C Major": "Place your first finger on the B string at fret 1.\nPlace your second finger on the D string at fret 2.\nPlace your third finger on the A string at fret 3.\nStrum from the A string.",
	"G Major": "Place your first finger on the A string at fret 2.\nPlace your second finger on the low E string at fret 3.\nPlace your third finger on the high E string at fret 3.\nStrum all six strings.",
	"D Major": "Place your first finger on the G string at fret 2.\nPlace your second finger on the high E string at fret 2.\nPlace your third finger on the B string at fret 3.\nStrum from the D string.",
	"A Minor": "Place your first finger on the B string at fret 1.\nPlace your second finger on the D string at fret 2.\nPlace your third finger on the G string at fret 2.\nStrum from the A string.",
	"E Minor": "Place your first finger on the A string at fret 2.\nPlace your second finger on the D string at fret 2.\nStrum all six strings.",
	"F Major": "Barre the first fret with your first finger.\nPlace your second finger on the G string at fret 2.\nForm the remaining E major shape.",
	"A Major": "Place your fingers on the D, G and B strings at fret 2.\nStrum from the A string."
}

var learned_chords = {}
var xp_popup_position: Vector2

@onready var title_label = $Background/TitleLabel
@onready var chord_title = $Background/LearningPanel/HBoxContainer/InfoContainer/ChordTitle
@onready var feedback_label = $Background/LearningPanel/HBoxContainer/InfoContainer/FeedbackLabel
@onready var chord_diagram = $Background/LearningPanel/HBoxContainer/ChordDiagram
@onready var xp_popup = $Background/XPPopup

@onready var level_text = $Background/XPContainer/VBoxContainer/LevelText
@onready var xp_bar = $Background/XPContainer/VBoxContainer/XPBar
@onready var xp_text = $Background/XPContainer/VBoxContainer/XPText

func _ready():
	title_label.text = "CHORD TRAINING"
	chord_title.text = "SELECT A CHORD"
	feedback_label.text = "Choose a chord to begin learning."
	chord_diagram.texture = null

	xp_popup_position = xp_popup.position
	xp_popup.visible = false

	update_xp_ui()

	$Background/ChordList/CButton.pressed.connect(func(): select_chord("C Major"))
	$Background/ChordList/GButton.pressed.connect(func(): select_chord("G Major"))
	$Background/ChordList/DButton.pressed.connect(func(): select_chord("D Major"))
	$Background/ChordList/AmButton.pressed.connect(func(): select_chord("A Minor"))
	$Background/ChordList/EmButton.pressed.connect(func(): select_chord("E Minor"))
	$Background/ChordList/FButton.pressed.connect(func(): select_chord("F Major"))
	$Background/ChordList/AButton.pressed.connect(func(): select_chord("A Major"))

func select_chord(chord_name: String):
	chord_title.text = chord_name
	chord_diagram.texture = chord_diagrams[chord_name]
	feedback_label.text = chord_instructions[chord_name]

	if not learned_chords.has(chord_name):
		learned_chords[chord_name] = true

		PlayerData.learn_chord(chord_name)
		PlayerData.add_xp(5)
		update_xp_ui()

		show_xp_popup("+5 XP")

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

func _on_menu_button_pressed():
	get_tree().change_scene_to_file("res://Main_Menu.tscn")
