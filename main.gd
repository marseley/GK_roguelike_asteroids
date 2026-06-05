extends Node2D

@onready var ship = $Ship
@onready var xp_bar = $ProgressBar
@onready var upgrade_menu = $CanvasLayer/Control

func _ready() -> void:
	upgrade_menu.ship = ship
	var xp_comp = ship.get_node("ExperienceComponent")
	
	# 1. Łączymy sygnał zmiany XP z paskiem
	xp_comp.xp_changed.connect(_on_xp_changed)
	
	# 2. Łączymy sygnał Level Up z włączeniem menu!
	xp_comp.leveled_up.connect(upgrade_menu.toggle_menu)
	
	# Ustawiamy pasek na start
	_on_xp_changed(xp_comp.current_xp, xp_comp.max_xp)

# Funkcja aktualizująca pasek
func _on_xp_changed(current: int, maximum: int) -> void:
	xp_bar.max_value = maximum
	xp_bar.value = current
