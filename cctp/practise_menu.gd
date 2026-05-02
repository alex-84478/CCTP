extends Control

var progressions = [
	{ "key": "C", "numerals": ["I", "V", "vi", "IV"] },
	{ "key": "G", "numerals": ["I", "vi", "IV", "V"] },
	{ "key": "D", "numerals": ["ii", "V", "I", "I"] },
	{ "key": "A", "numerals": ["I", "IV", "V", "IV"] }
]
var chord_options =  ["C", "D", "E", "F", "G", "A", "B",
	"Am", "Bm", "Cm", "Dm", "Em", "Fm", "Gm"]
var current_progression = []
var current_key = ""
var key_map = {
	"C": {
		"I": "C",
		"ii": "Dm",
		"iii": "Em",
		"IV": "F",
		"V": "G",
		"vi": "Am",
		"vii°": "Bdim"
	},
	"G": {
		"I": "G",
		"ii": "Am",
		"iii": "Bm",
		"IV": "C",
		"V": "D",
		"vi": "Em",
		"vii°": "F#dim"
	},
	"D": {
		"I": "D",
		"ii": "Em",
		"iii": "F#m",
		"IV": "G",
		"V": "A",
		"vi": "Bm",
		"vii°": "C#dim"
	},
	"A": {
		"I": "A",
		"ii": "Bm",
		"iii": "C#m",
		"IV": "D",
		"V": "E",
		"vi": "F#m",
		"vii°": "G#dim"
	}
}

func _ready():
	_update_xp_ui()
	setup_dropdowns()
	pick_progression()
	display_progression()

func _update_xp_ui():
	$Background/XPContainer/VBoxContainer/LevelText.text\
	 = "Player Name - Level " + str(PlayerData.level)
	$Background/XPContainer/VBoxContainer/XPBar.value = PlayerData.xp
	$Background/XPContainer/VBoxContainer/XPBar.max_value = PlayerData.xp_to_next
	$Background/XPContainer/VBoxContainer/XPText.text\
	 = str(PlayerData.xp) + " / " + str(PlayerData.xp_to_next) + " XP"

func _add_xp(amount):
	PlayerData.xp += amount
	if PlayerData.xp >= PlayerData.xp_to_next:
		PlayerData.xp -= PlayerData.xp_to_next
		PlayerData.level += 1
		PlayerData.xp_to_next += 50
		_update_xp_ui()


func _on_menu_button_pressed() -> void:
	get_tree().change_scene_to_file("res://Main_Menu.tscn")

func setup_dropdowns():
	for i in range(1,5):
		var dropdown = $HBoxContainer.get_node("OptionButton" + str(i))
		dropdown.clear()
		for chord in chord_options:
			dropdown.add_item(chord)
			
func pick_progression():
	var data = progressions.pick_random()
	current_key = data["key"]
	current_progression = data["numerals"]
	$Background/HBoxContainer/KeyLabel.text = "Key: " + current_key

func display_progression():
	$Background/HBoxContainer/ProgressionLabel.text = " - ".join(current_progression)
	
func get_player_progression():
	return [
		$HBoxContainer/OptionButton1.get_item_text($HBoxContainer/OptionButton1.selected),
		$HBoxContainer/OptionButton2.get_item_text($HBoxContainer/OptionButton2.selected),
		$HBoxContainer/OptionButton3.get_item_text($HBoxContainer/OptionButton3.selected),
		$HBoxContainer/OptionButton4.get_item_text($HBoxContainer/OptionButton4.selected)
	]
	
func check_progression():
	var player = get_player_progression()

	var correct = true

	for i in range(4):
		if player[i] != get_correct_chord(i):
			correct = false

	if correct:
		$Background/FeedbackLabel.text = "CORRECT!"
		$Background/FeedbackLabel.modulate = Color.LAWN_GREEN
		PlayerData.add_xp(50)
		next_progression()
	else:
		$Background/FeedbackLabel.text = "TRY AGAIN"
		$Background/FeedbackLabel.modulate = Color.RED

		$ResetTimer.start()
		
func get_correct_chord(index):
	return key_map[current_key][current_progression[index]]
	
func _on_check_button_pressed():
	check_progression()
	

func _on_reset_timer_timeout():
	display_progression()
	$Background/FeedbackLabel.text = ""

func next_progression():
	pick_progression()
	display_progression()
	$Background/FeedbackLabel.text = ""
