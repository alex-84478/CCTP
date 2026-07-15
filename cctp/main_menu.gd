extends Control

@onready var progress_panel = $Background/ProgressPanel
@onready var settings_panel = $Background/SettingsPanel
@onready var account_panel = $Background/AccountPanel

@onready var level_text = $Background/XPContainer/VBoxContainer/LevelText
@onready var xp_bar = $Background/XPContainer/VBoxContainer/XPBar
@onready var xp_text = $Background/XPContainer/VBoxContainer/XPText

@onready var progress_level_label = $Background/ProgressPanel/VBoxContainer/LevelLabel
@onready var tuning_label = $Background/ProgressPanel/VBoxContainer/TuningLabel
@onready var chords_label = $Background/ProgressPanel/VBoxContainer/ChordsLabel
@onready var quiz_label = $Background/ProgressPanel/VBoxContainer/QuizLabel
@onready var progression_label = $Background/ProgressPanel/VBoxContainer/ProgressionLabel

@onready var volume_slider = $Background/SettingsPanel/VBoxContainer/VolumeSlider
@onready var volume_value = $Background/SettingsPanel/VBoxContainer/VolumeValue

@onready var name_input = $Background/AccountPanel/VBoxContainer/NameInput
@onready var save_name_button = $Background/AccountPanel/VBoxContainer/SaveNameButton
@onready var saved_label = $Background/AccountPanel/VBoxContainer/SavedLabel

func _ready():
	setup_panels()
	setup_volume()
	setup_account()
	update_xp_ui()
	update_progress_ui()

func setup_panels():
	progress_panel.visible = false
	progress_panel.scale = Vector2(0.8, 0.8)

	settings_panel.visible = false
	settings_panel.scale = Vector2(0.8, 0.8)

	account_panel.visible = false
	account_panel.scale = Vector2(0.8, 0.8)

func setup_volume():
	var master_bus = AudioServer.get_bus_index("Master")
	var current_volume = AudioServer.get_bus_volume_db(master_bus)

	volume_slider.value = db_to_linear(current_volume) * 100
	volume_value.text = str(round(volume_slider.value)) + "%"

	volume_slider.value_changed.connect(change_volume)

func setup_account():
	name_input.text = PlayerData.player_name
	saved_label.text = ""
	save_name_button.pressed.connect(save_player_name)

func save_player_name():
	PlayerData.set_player_name(name_input.text)

	name_input.text = PlayerData.player_name
	saved_label.text = "Name saved!"

	update_xp_ui()

func change_volume(value: float):
	var master_bus = AudioServer.get_bus_index("Master")

	if value <= 0:
		AudioServer.set_bus_mute(master_bus, true)
	else:
		AudioServer.set_bus_mute(master_bus, false)
		AudioServer.set_bus_volume_db(
			master_bus,
			linear_to_db(value / 100.0)
		)

	volume_value.text = str(round(value)) + "%"

func open_panel(panel):
	panel.visible = true
	panel.scale = Vector2(0.8, 0.8)
	panel.modulate.a = 1.0

	var tween = create_tween()

	tween.tween_property(
		panel,
		"scale",
		Vector2.ONE,
		0.2
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func close_panel(panel):
	var tween = create_tween()

	tween.tween_property(
		panel,
		"scale",
		Vector2(0.8, 0.8),
		0.2
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)

	tween.parallel().tween_property(
		panel,
		"modulate:a",
		0.0,
		0.2
	)

	await tween.finished
	panel.visible = false

func update_xp_ui():
	level_text.text = PlayerData.player_name + " - Level " + str(PlayerData.level)
	xp_bar.max_value = PlayerData.xp_to_next
	xp_bar.value = PlayerData.xp
	xp_text.text = str(PlayerData.xp) + " / " + str(PlayerData.xp_to_next) + " XP"

func update_progress_ui():
	progress_level_label.text = "CURRENT LEVEL: " + str(PlayerData.level)
	tuning_label.text = "STRINGS TUNED: " + str(PlayerData.tuned_strings) + " / 6"
	chords_label.text = "CHORDS LEARNED: " + str(PlayerData.learned_chords.size()) + " / 7"
	quiz_label.text = "QUIZ ANSWERS CORRECT: " + str(PlayerData.quiz_correct)
	progression_label.text = "PROGRESSIONS COMPLETED: " + str(PlayerData.completed_progressions.size()) + " / 3"

func _on_progress_button_pressed():
	update_progress_ui()
	open_panel(progress_panel)

func _on_progress_close_button_pressed():
	close_panel(progress_panel)

func _on_settings_button_pressed():
	open_panel(settings_panel)

func _on_settings_close_button_pressed():
	close_panel(settings_panel)

func _on_account_button_pressed():
	saved_label.text = ""
	name_input.text = PlayerData.player_name
	open_panel(account_panel)

func _on_account_close_button_pressed():
	close_panel(account_panel)

func _on_tuner_button_pressed():
	get_tree().change_scene_to_file("res://Tuning_Menu.tscn")

func _on_practise_button_pressed():
	get_tree().change_scene_to_file("res://Practise_Hub.tscn")

func _on_chords_button_pressed():
	get_tree().change_scene_to_file("res://Chords_Menu.tscn")
