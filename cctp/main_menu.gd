extends Control

func _ready():
	$Background/ProgressPanel.visible = false
	$Background/ProgressPanel.scale = Vector2(0.8, 0.8)
	$Background/SettingsPanel.visible = false
	$Background/SettingsPanel.scale = Vector2(0.8, 0.8)
	$Background/AccountPanel.visible = false
	$Background/AccountPanel.scale = Vector2(0.8, 0.8)
	_update_xp_ui()
   
func _on_progress_button_pressed():
	var panel = $Background/ProgressPanel
	panel.visible = true
	panel.scale = Vector2(0.8, 0.8)
	panel.modulate.a = 1
	
	var tween = create_tween()
	tween.tween_property(panel,"scale",Vector2(1,1),0.2)\
	.set_trans(Tween.TRANS_BACK)\
	.set_ease(Tween.EASE_OUT)
func _on_progress_close_button_pressed():
	var panel = $Background/ProgressPanel
	
	var tween = create_tween()
	
	tween.tween_property(panel,"scale",Vector2(0.8,0.8),0.2)\
	.set_trans(Tween.TRANS_BACK)\
	.set_ease(Tween.EASE_IN)
	
	tween.tween_property(panel,"modulate:a",0.0,0.2)
	
	tween.finished.connect(_on_progress_close_finished)
func _on_progress_close_finished():
	$Background/ProgressPanel.visible = false

func _on_settings_button_pressed():
	var panel = $Background/SettingsPanel
	panel.visible = true
	panel.scale = Vector2(0.8, 0.8)
	panel.modulate.a = 1
	
	var tween = create_tween()
	tween.tween_property(panel,"scale",Vector2(1,1),0.2)\
	.set_trans(Tween.TRANS_BACK)\
	.set_ease(Tween.EASE_OUT)
func _on_settings_close_button_pressed():
	var panel = $Background/SettingsPanel
	
	var tween = create_tween()
	
	tween.tween_property(panel,"scale",Vector2(0.8,0.8),0.2)\
	.set_trans(Tween.TRANS_BACK)\
	.set_ease(Tween.EASE_IN)
	
	tween.tween_property(panel,"modulate:a",0.0,0.2)
	
	tween.finished.connect(_on_settings_close_finished)
func _on_settings_close_finished():
	$Background/SettingsPanel.visible = false

func _on_account_button_pressed():
	var panel = $Background/AccountPanel
	panel.visible = true
	panel.scale = Vector2(0.8, 0.8)
	panel.modulate.a = 1
	
	var tween = create_tween()
	tween.tween_property(panel,"scale",Vector2(1,1),0.2)\
	.set_trans(Tween.TRANS_BACK)\
	.set_ease(Tween.EASE_OUT)
func _on_account_close_button_pressed():
	var panel = $Background/AccountPanel
	
	var tween = create_tween()
	
	tween.tween_property(panel,"scale",Vector2(0.8,0.8),0.2)\
	.set_trans(Tween.TRANS_BACK)\
	.set_ease(Tween.EASE_IN)
	
	tween.tween_property(panel,"modulate:a",0.0,0.2)
	
	tween.finished.connect(_on_account_close_finished)
func _on_account_close_finished():
	$Background/AccountPanel.visible = false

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


func _on_tuner_button_pressed():
	get_tree().change_scene_to_file("res://Tuning_Menu.tscn")

func _on_practise_button_pressed():
	get_tree().change_scene_to_file("res://Practise_Menu.tscn")


func _on_chords_button_pressed():
	get_tree().change_scene_to_file("res://Chords_Menu.tscn")
