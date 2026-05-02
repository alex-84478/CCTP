extends Control

var current_string = 1
var pitch_offsets = {}
var in_tune_timer = 0.0
var string_tuned = {}

var sounds = {
	1: preload("res://Assets/Sounds/sustained-low-e-acoustic-guitar_E.wav"),
	2: preload("res://Assets/Sounds/sustained-low-a-acoustic-guitar_A.wav"),
	3: preload("res://Assets/Sounds/sustained-middle-d-acoustic-guitar_D.wav"),
	4: preload("res://Assets/Sounds/sustained-middle-g-acoustic-guitar_G.wav"),
	5: preload("res://Assets/Sounds/middle-b-acoustic-guitar_B.wav"),
	6: preload("res://Assets/Sounds/sustained-high-e-acoustic-guitar_E.wav")}

var vibrations = {}
var original_positions = {}
var string_nodes = {}

func _ready():
	_update_xp_ui()
	for i in range(1,7):
		vibrations[i] = 0.0
		pitch_offsets[i] = randf_range(-5, 5)
		var node = get_node("Background/Strings/String" + str(i) + "/Visual")
		string_nodes[i] = node
		original_positions[i] = node.position
		string_tuned[i] = false

func _update_xp_ui():
	$Background/XPContainer/VBoxContainer/LevelText.text = "Player Name - Level " + str(PlayerData.level)

	var xp_bar = $Background/XPContainer/VBoxContainer/XPBar

	var tween = create_tween()
	tween.tween_property(xp_bar, "value", PlayerData.xp, 0.4)

	xp_bar.max_value = PlayerData.xp_to_next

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

func _input(event):
	if event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_1: select_string(1)
			KEY_2: select_string(2)
			KEY_3: select_string(3)
			KEY_4: select_string(4)
			KEY_5: select_string(5)
			KEY_6: select_string(6)
			KEY_UP: tune_up()
			KEY_DOWN: tune_down()
			
func select_string(id):
	current_string = id
	in_tune_timer = 0
	$AudioPlayer.stream = sounds[id]
	$AudioPlayer.pitch_scale = 1.0 + (pitch_offsets[current_string] * 0.05)
	$AudioPlayer.play()
	start_vibration(id)
	
func tune_up():
	pitch_offsets[current_string] += 0.2
	pitch_offsets[current_string] = clamp(pitch_offsets[current_string], -3, 3)
	update_pitch()

func tune_down():
	pitch_offsets[current_string] -= 0.2
	pitch_offsets[current_string] = clamp(pitch_offsets[current_string], -3, 3)
	update_pitch()
	
func update_pitch():
	$AudioPlayer.pitch_scale = clamp(1.0 + (pitch_offsets[current_string] * 0.05), 0.5, 1.5)
	update_feedback()
	
func update_feedback():
	if pitch_offsets[current_string] > 0.3:
		$Background/FeedbackLabel.text = "TUNE DOWN"
		$Background/FeedbackLabel.modulate = Color.LIGHT_CYAN
		string_tuned[current_string] = false
	elif pitch_offsets[current_string] < -0.3:
		$Background/FeedbackLabel.text = "TUNE UP"
		$Background/FeedbackLabel.modulate = Color.LIGHT_CYAN
		string_tuned[current_string] = false
	else:
			$Background/FeedbackLabel.text = "PERFECT!"
			$Background/FeedbackLabel.modulate = Color.LAWN_GREEN
			if not string_tuned[current_string]:
				string_tuned[current_string] = true
				on_tuned()
			
func on_tuned():
	PlayerData.add_xp(10)
	show_xp_popup("+10 XP")
	_update_xp_ui()
	pitch_offsets[current_string] = 0.0
	in_tune_timer = 0
	
func start_vibration(id):
	vibrations[id] = 1.0
	
func _process(delta):
	for i in range(1,7):
		if vibrations[i] > 0:
			var string_node = string_nodes[i]
			vibrations[i] -= delta * 2.5
			var offset = sin(Time.get_ticks_msec() * 0.02) * vibrations[i] * 8
			var base_position = original_positions[i]
			string_node.position.y = base_position.y + offset
			if vibrations[i] <= 0:
				string_node.position = base_position
		

func show_xp_popup(text):
	var popup = $Background/XPPopup

	popup.text = text
	popup.visible = true
	popup.modulate.a = 1.0

	var start_pos = popup.position
	popup.position = start_pos + Vector2(0, 20)

	var tween = create_tween()

	tween.tween_property(popup, "position", start_pos, 0.4)
	tween.tween_property(popup, "modulate:a", 0.0, 0.4)

	tween.finished.connect(func():
		popup.visible = false
	)
	
