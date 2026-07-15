extends Node

var player_name: String = "Player Name"

var xp: int = 0
var level: int = 1
var xp_to_next: int = 100

var tuned_strings: int = 0
var learned_chords: Array = []
var quiz_correct: int = 0
var completed_progressions: Array = []

func add_xp(amount: int):
	xp += amount

	while xp >= xp_to_next:
		xp -= xp_to_next
		level += 1
		xp_to_next += 50

func mark_string_tuned():
	tuned_strings += 1
	tuned_strings = clamp(tuned_strings, 0, 6)

func learn_chord(chord_name: String):
	if not learned_chords.has(chord_name):
		learned_chords.append(chord_name)

func add_quiz_correct():
	quiz_correct += 1

func complete_progression(progression_index: int):
	if not completed_progressions.has(progression_index):
		completed_progressions.append(progression_index)

func set_player_name(new_name: String):
	var cleaned_name = new_name.strip_edges()

	if cleaned_name.is_empty():
		player_name = "Player Name"
	else:
		player_name = cleaned_name
