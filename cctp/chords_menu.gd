extends Control

var progressions = [["C", "G", "Am", "F"],
	["G", "D", "Em", "C"],
	["D", "A", "Bm", "G"],
	["A", "E", "F#m", "D"]]
var current_progression = []

func _pick_progression():
	current_progression = progressions.pick_random()

func _ready():
	_update_xp_ui()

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
