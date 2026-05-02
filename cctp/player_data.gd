extends Node

var xp = 0
var level = 1
var xp_to_next = 100

func add_xp(amount):
	xp += amount

	if xp >= xp_to_next:
		xp -= xp_to_next
		level += 1
		xp_to_next += 50
		
