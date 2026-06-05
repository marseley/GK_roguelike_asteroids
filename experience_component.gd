extends Node

signal xp_changed(current_xp: int, max_xp: int)
signal leveled_up()

@export var max_xp: int = 100
var current_xp: int = 0
var level: int = 1

# Mnożnik XP
var xp_multiplier: float = 1.0

func add_xp(amount: int) -> void:
	# int() zaokrągla wynik do liczby całkowitej
	var boosted_xp = int(amount * xp_multiplier)
	
	current_xp += boosted_xp
	
	# Sprawdzamy, czy awansowaliśmy
	if current_xp >= max_xp:
		level_up()
	else:
		xp_changed.emit(current_xp, max_xp)

func level_up() -> void:
	level += 1
	current_xp -= max_xp 
	max_xp = int(max_xp * 1.5) 
	
	xp_changed.emit(current_xp, max_xp)
	leveled_up.emit()
