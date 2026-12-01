extends Area2D

# --- Edytowalne parametry w Inspektorze ---
@export var speed: float = 150.0

@export_category("Pokolenia Asteroidy")
## Ilosc pokolen asteroidy
@export var max_generations: int = 2
## O ile zmniejsza się rozmiar z każdym pokoleniem 
@export var scale_decrease: float = 0.4
## Przeskalowanie prędkosci dzieci
@export var child_speed_scale: float = 1.2

@export_category("Kąty Rozbicia")
## Minimalny kąt odchylenia od trajektorii pocisku (w stopniach)
@export var min_spread_angle: float = 30.0
## Maksymalny kąt odchylenia od trajektorii pocisku (w stopniach)
@export var max_spread_angle: float = 80.0

# --- Zmienne wewnętrzne ---
var velocity: Vector2 = Vector2.ZERO
## Aktualne pokolenie tej asteroidy 
var current_generation: int = 0

func _ready() -> void:
	# Automatyczne skalowanie na bazie aktualnego pokolenia
	var current_scale = 1.0 - (current_generation * scale_decrease)
	scale = Vector2.ONE * max(current_scale, 0.1) 
	
	if current_generation == 0 and velocity == Vector2.ZERO:
		var random_angle = randf_range(0, TAU)
		rotation = random_angle
		velocity = Vector2.RIGHT.rotated(random_angle) * speed
	
	# Sygnały kolizji
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered) 

func _process(delta: float) -> void:
	position += velocity * delta
	_handle_screen_wrapping()

func _handle_screen_wrapping() -> void:
	var screen_size = get_viewport_rect().size
	if position.x < 0: position.x = screen_size.x
	elif position.x > screen_size.x: position.x = 0
	
	if position.y < 0: position.y = screen_size.y
	elif position.y > screen_size.y: position.y = 0

# --- GŁÓWNA LOGIKA ROZBICIA ---
func explode(projectile_velocity: Vector2) -> void:
	
	# 1. SZUKAMY GRACZA I DODAJEMY XP
	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		var player_ship = players[0]
		var xp_comp = player_ship.get_node_or_null("ExperienceComponent")
		if xp_comp:
			# Kalkulacja XP: Pokolenie 0 daje 30 XP, Pokolenie 1 daje 20 XP itd.
			var xp_to_give = 30 - (current_generation * 10)
			xp_to_give = max(xp_to_give, 10) # Zabezpieczenie, żeby minimalnie dawało 10 XP
			
			xp_comp.add_xp(xp_to_give)
			print("Gracz otrzymuje ", xp_to_give, " XP za zniszczenie asteroidy gen: ", current_generation)
			
	if current_generation < max_generations:
		# Pobieramy kierunek pocisku
		var base_direction = projectile_velocity.normalized()
		
		# Losujemy kąty odchylenia 
		var angle_left = deg_to_rad(randf_range(min_spread_angle, max_spread_angle))
		var angle_right = deg_to_rad(randf_range(min_spread_angle, max_spread_angle))
		
		# Nowe wektory kierunkowe dla nowych asteroid 
		var dir_1 = base_direction.rotated(angle_left)
		var dir_2 = base_direction.rotated(-angle_right)
		
		# Spawnujemy nowe asteroidy
		_spawn_sub_asteroid(dir_1)
		_spawn_sub_asteroid(dir_2)
		
	# Asteroida-rodzic znika z gry
	queue_free()

func _spawn_sub_asteroid(new_direction: Vector2) -> void:
	var asteroid_scene = load(scene_file_path)
	var sub_asteroid = asteroid_scene.instantiate()
	
	# Przekazujemy parametry konfiguracyjne do potomka
	sub_asteroid.current_generation = self.current_generation + 1
	sub_asteroid.max_generations = self.max_generations
	sub_asteroid.scale_decrease = self.scale_decrease
	sub_asteroid.min_spread_angle = self.min_spread_angle
	sub_asteroid.max_spread_angle = self.max_spread_angle
	
	# Nadajemy prędkość i rotację nowej asteroidzie
	sub_asteroid.speed = self.speed * child_speed_scale 
	sub_asteroid.velocity = new_direction * sub_asteroid.speed
	sub_asteroid.rotation = new_direction.angle()
	
	# Ustawiamy pozycję startową w miejscu śmierci rodzica
	sub_asteroid.position = self.position
	
	# Dodajemy obiekt do głównego drzewa gry
	get_parent().call_deferred("add_child", sub_asteroid)

# --- REAKCJA NA KOLIZJE ---

func _on_body_entered(body: Node2D) -> void:
	# KOLIZJA ZE STATKIEM
	if body.name == "Ship":
		print("BUM! Asteroida uderzyła w statek!")
		
		if body.has_method("die"):
			body.die("Asteroida")
		
		# -- For debbuging use only --
		#Asteroida też wybucha przy uderzeniu w statek
		#explode(Vector2.ZERO)
		

func _on_area_entered(other_area: Area2D) -> void:
	# TRAFIENIE POCISKIEM
	
	# --- PRINTY DO DEBUGGOWANIA ---
	#print("Grupy tego obiektu to: ", other_area.get_groups())
	#print("Asteroida dotknęła obiektu o nazwie: ", other_area.name)
	
	if other_area.is_in_group("projectiles"):
		print("Trafienie pociskiem!")
		# Pobieramy wektor prędkości pocisku 
		var projectile_vel = other_area.velocity if "velocity" in other_area else Vector2.RIGHT
		
		explode(projectile_vel)
		other_area.queue_free() # Niszczymy pocisk po zderzeniu

func freeze() -> void:
	# 1. Zerujemy prędkość, aby asteroida natychmiast stanęła w miejscu
	velocity = Vector2.ZERO
	
	# 2. Całkowicie wyłączamy funkcję _process(delta) dla tego obiektu.
	set_process(false)
	
	# 3. Wyłączamy kolizje
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)
