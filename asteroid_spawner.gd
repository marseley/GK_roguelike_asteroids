extends Node

@export_category("Konfiguracja Główca")
@export var asteroid_scene: PackedScene
@export var player: Node2D 
## Minimalna bezpieczna odległość spawnu od gracza 
@export var safe_distance: float = 300.0 

@export var ufo_scene: PackedScene
@export var fast_scene: PackedScene
@export var swarm_scene: PackedScene

## PLANOWANIE FALI
## Ponizsze tabice wypelnianie sa parametrami dla kolejnych fal asteroid
## Kolejnym falom odpowiadaja kolejne inteksy tablic
## np. dla pierwszej fali parametry znajduja sie na indeksie 0 kazdej tablicy
## po ukonczeniu wszystkich fal ostatnia z nich jest powtarzana w nieskonczonosc

@export_category("Ustawienia Fal")
## Ile asteroid ma się pojawić w danej fali 
@export var wave_asteroid_counts: Array[int] = [2, 6, 9, 15]
## Całkowity czas trwania każdej fali w sekundach
@export var wave_durations: Array[float] = [30.0, 50.0, 75.0, 120.0]
## Jaki procent czasu fali zajmuje spawnowanie (np. 0.4 = 40% czasu to spawn, 60% to spokój)
@export var wave_active_ratios: Array[float] = [0.4, 0.4, 0.6, 0.6]

@export_category("Specjalne Zagrożenia w Falach")
## Ile razy w danej fali pojawi się UFO / Formacja / Rój (indeks = numer fali)
@export var wave_ufo_counts: Array[int] = [1, 2, 3, 3]
@export var wave_fast_formations: Array[int] = [0, 2, 4, 5]
@export var wave_swarm_counts: Array[int] = [2, 3, 4, 4]

var current_wave: int = 0
var spawned_in_current_wave: int = 0
var is_spawning_active: bool = true

var wave_timer: Timer
var spawn_timer: Timer

func _ready() -> void:
	randomize()
	add_to_group("spawners")
	_setup_timers()
	start_wave(0)

func _setup_timers() -> void:
	wave_timer = Timer.new()
	wave_timer.one_shot = true
	wave_timer.timeout.connect(_on_wave_finished)
	add_child(wave_timer)
	
	spawn_timer = Timer.new()
	spawn_timer.timeout.connect(_spawn_asteroid)
	add_child(spawn_timer)

func stop_spawning() -> void:
	is_spawning_active = false
	spawn_timer.stop()
	wave_timer.stop()
	print("Spawner: Działanie zatrzymane z powodu śmierci gracza.")

func start_wave(wave_index: int) -> void:
	# Blokada, jeśli spawner został zatrzymany
	if not is_spawning_active: return
	
	# Zabezpieczenie przed końcem gry (jeśli skończą się zdefiniowane fale, zapętlamy ostatnią)
	current_wave = min(wave_index, wave_asteroid_counts.size() - 1)
	# Prawdziwy numer fali (current_wave zatrzymuje się na ostatniej zdefiniowanej)
	RunStats.set_wave(wave_index + 1)
	spawned_in_current_wave = 0
	
	var total_time = wave_durations[current_wave]
	var active_time = total_time * wave_active_ratios[current_wave]
	var asteroids_to_spawn = wave_asteroid_counts[current_wave]
	
	# Obliczamy odstęp czasowy między pojawieniem się pojedynczych asteroid
	var spawn_interval = active_time / float(asteroids_to_spawn)
	
	print("--- START FALI ", current_wave + 1, " ---")
	print("Czas: ", total_time, "s | Aktywny spawn: ", active_time, "s | Asteroidy: ", asteroids_to_spawn)
	
	wave_timer.start(total_time)
	spawn_timer.start(spawn_interval)
	
	_schedule_special_enemies(current_wave, active_time)

func _on_wave_finished() -> void:
	# Blokada, jeśli spawner został zatrzymany
	if not is_spawning_active: return
	
	print("Koniec fali. Zaczynamy kolejną!")
	start_wave(current_wave + 1)

func _spawn_asteroid() -> void:
	# Blokada, jeśli spawner został zatrzymany
	if not is_spawning_active: return
	
	if spawned_in_current_wave >= wave_asteroid_counts[current_wave]:
		spawn_timer.stop() # Wyłączamy spawn, zaczyna się "czas spokoju" w fali
		return
		
	if not asteroid_scene: return
	
	var asteroid = asteroid_scene.instantiate()
	var spawn_pos = _get_safe_spawn_position()
	
	asteroid.global_position = spawn_pos
	
	# Obliczamy wektor celujący mniej więcej w środek ekranu
	var screen_center = get_viewport().get_visible_rect().size / 2.0
	var direction_to_center = (screen_center - spawn_pos).normalized()
	
	# Dodajemy losowe odchylenie 
	var random_deviation = randf_range(-0.5, 0.5)
	direction_to_center = direction_to_center.rotated(random_deviation)
	
	# Wymuszamy prędkość startową na asteroidzie (z losowym odchyleniem)
	if "velocity" in asteroid:
		var random_speed_boost = randf_range(0.8, 1.2)
		var base_speed = asteroid.speed if "speed" in asteroid else 150.0
		asteroid.velocity = direction_to_center * (base_speed * random_speed_boost)
	
	get_parent().add_child(asteroid)
	spawned_in_current_wave += 1

# --- LOGIKA POJAWIANIA SIĘ NA KRAWĘDZIACH ---
func _get_safe_spawn_position() -> Vector2:
	var screen_size = get_viewport().get_visible_rect().size
	var spawn_margin = 0.0 # Pojawią się 0 pikseli za ekranem
	var final_pos = Vector2.ZERO
	
	# Próbujemy znaleźć bezpieczne miejsce max 30 razy 
	for i in range(30):
		var side = randi() % 4 # 0=Góra, 1=Prawa, 2=Dół, 3=Lewa
		
		match side:
			0: # Góra
				final_pos = Vector2(randf_range(0, screen_size.x), -spawn_margin)
			1: # Prawa
				final_pos = Vector2(screen_size.x + spawn_margin, randf_range(0, screen_size.y))
			2: # Dół
				final_pos = Vector2(randf_range(0, screen_size.x), screen_size.y + spawn_margin)
			3: # Lewa
				final_pos = Vector2(-spawn_margin, randf_range(0, screen_size.y))
				
		# Sprawdzamy czy jest poza bezpiczna strefa gracza
		if player and is_instance_valid(player):
			if final_pos.distance_to(player.global_position) > safe_distance:
				return final_pos 
		else:
			return final_pos # Jeśli gracz zginął lub go nie ma
			
	return final_pos 
	
	
	
	# --- SYSTEM SPAWNOWANIA NOWYCH WROGÓW ---
func _schedule_special_enemies(wave: int, active_time: float) -> void:
	# 1. UFO
	var ufos = wave_ufo_counts[min(wave, wave_ufo_counts.size() - 1)]
	for i in range(ufos):
		_delayed_spawn(randf_range(2.0, active_time), _spawn_ufo)
		
	# 2. Formacja Liniowa (Fast)
	var formations = wave_fast_formations[min(wave, wave_fast_formations.size() - 1)]
	for i in range(formations):
		_delayed_spawn(randf_range(1.0, active_time), _spawn_linear_formation)
		
	# 3. Rój (Swarm) - równomiernie rozłożony na cały czas trwania fali
	var swarms = wave_swarm_counts[min(wave, wave_swarm_counts.size() - 1)]
	if swarms > 0:
		var total_time = wave_durations[wave]
		var interval = total_time / float(swarms)
		for i in range(swarms):
			var delay = (i * interval) + (interval * 0.2)
			_delayed_spawn(delay, _spawn_swarm)

func _delayed_spawn(delay: float, spawn_func: Callable) -> void:
	await get_tree().create_timer(delay).timeout
	if is_spawning_active:
		spawn_func.call()

func _spawn_ufo() -> void:
	if not ufo_scene: return
	var ufo = ufo_scene.instantiate()
	ufo.global_position = _get_safe_spawn_position()
	ufo.player = player
	get_parent().add_child(ufo)

func _spawn_linear_formation() -> void:
	if not fast_scene: return
	var screen = get_viewport().get_visible_rect().size
	var count = 4 # Liczba statków w szyku
	var spacing = 90.0
	var horizontal = randi() % 2 == 0 # Losowo: z lewej w prawo LUB z góry w dół
	
	if horizontal:
		var start_y = randf_range(100, screen.y - (count * spacing))
		for i in range(count):
			var enemy = fast_scene.instantiate()
			enemy.global_position = Vector2(-40, start_y + i * spacing)
			enemy.velocity = Vector2.RIGHT * enemy.speed
			enemy.rotation = 0.0
			get_parent().add_child(enemy)
	else:
		var start_x = randf_range(100, screen.x - (count * spacing))
		for i in range(count):
			var enemy = fast_scene.instantiate()
			enemy.global_position = Vector2(start_x + i * spacing, -40)
			enemy.velocity = Vector2.DOWN * enemy.speed
			enemy.rotation = PI / 2.0
			get_parent().add_child(enemy)

func _spawn_swarm() -> void:
	if not swarm_scene or not is_instance_valid(player): return
	var count = 6
	var center = player.global_position
	var screen = get_viewport().get_visible_rect().size
	
	# Wyliczamy dystans do najdalszego rogu ekranu, aby każdy dron pojawił się poza widokiem
	var corners = [Vector2.ZERO, Vector2(screen.x, 0), Vector2(0, screen.y), screen]
	var max_dist = 0.0
	for c in corners:
		max_dist = max(max_dist, center.distance_to(c))
	var radius = max_dist + 60.0
	
	for i in range(count):
		var angle = (TAU / count) * i
		var spawn_pos = center + Vector2(cos(angle), sin(angle)) * radius
		var drone = swarm_scene.instantiate()
		drone.global_position = spawn_pos
		drone.setup(center)
		get_parent().add_child(drone)
