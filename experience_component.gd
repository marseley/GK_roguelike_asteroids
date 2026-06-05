extends Node

# Tworzymy własne sygnały (megafony)
signal xp_changed(current_xp: int, max_xp: int)
signal leveled_up()

@export var max_xp: int = 100
var current_xp: int = 0
var level: int = 1

func add_xp(amount: int) -> void:
	current_xp += amount
	
	# Sprawdzamy, czy awansowaliśmy
	if current_xp >= max_xp:
		level_up()
	else:
		# Wysyłamy sygnał do paska XP, żeby się zaktualizował
		xp_changed.emit(current_xp, max_xp)

func level_up() -> void:
	level += 1
	current_xp -= max_xp # Przenosimy nadmiar XP na kolejny poziom
	max_xp = int(max_xp * 1.5) # Każdy kolejny poziom wymaga więcej XP!
	
	# Aktualizujemy pasek na nowym poziomie
	xp_changed.emit(current_xp, max_xp)
	
	# KRZYCZYMY DO GRY: Pokaż menu!
	leveled_up.emit()
