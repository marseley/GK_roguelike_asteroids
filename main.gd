extends Node2D

@onready var ship = $Ship
@onready var xp_bar = $ProgressBar
@onready var upgrade_menu = $CanvasLayer/Control

func _enter_tree() -> void:
	# _enter_tree rusza przed _ready dzieci, więc spawner zapisze już fale nowego podejścia
	RunStats.start_run()

func _ready() -> void:
	upgrade_menu.ship = ship
	var xp_comp = ship.get_node("ExperienceComponent")
	
	# 1. Łączymy sygnał zmiany XP z paskiem
	xp_comp.xp_changed.connect(_on_xp_changed)
	
	# 2. Łączymy sygnał Level Up z włączeniem menu!
	xp_comp.leveled_up.connect(upgrade_menu.toggle_menu)
	
	# Ustawiamy pasek na start
	_on_xp_changed(xp_comp.current_xp, xp_comp.max_xp)
	
	RunStats.run_ended.connect(_show_game_over, CONNECT_DEFERRED)

# Ekran końca gry ze statystykami (do screenshota w ankiecie)
func _show_game_over(_run: Dictionary) -> void:
	var layer = CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	
	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(center)
	
	var panel = PanelContainer.new()
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0, 0, 0, 0.8)
	style.set_content_margin_all(32)
	style.set_corner_radius_all(8)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	
	var label = Label.new()
	label.text = RunStats.summary_text()
	label.add_theme_font_size_override("font_size", 28)
	panel.add_child(label)

# Funkcja aktualizująca pasek
func _on_xp_changed(current: int, maximum: int) -> void:
	xp_bar.max_value = maximum
	xp_bar.value = current

func _unhandled_input(event: InputEvent) -> void:
	# Sprawdzamy, czy gracz wcisnął fizyczny klawisz "4" na klawiaturze
	if event is InputEventKey and event.pressed and event.keycode == KEY_4:
		print("Wykryto klawisz 4! Resetuję całą grę...")
		
		# Przeładowujemy całą scenę Main od zera. 
		# Wszystkie skrypty (w tym XP współpracownika i Spawner) wrócą do stanu fabrycznego.
		get_tree().reload_current_scene()
