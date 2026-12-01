extends Marker2D

@export_category("Scena Pocisku")
@export var projectile_scene: PackedScene

@export_category("Statystyki Broni")
## Szybkostrzelność (w sekundach)
@export var fire_rate: float = 0.25
## Prędkość lotu pocisku
@export var projectile_speed: float = 500.0
## Rozmiar pocisku (skala)
@export var projectile_size: float = 1.0

@export_category("Multishot")
## Poziom wielostrzału. Co 2 poziomy +1 pełny pocisk (maks. 5 pocisków przy poziomie 8).
## Nieparzysty poziom = najnowszy pocisk jest jeszcze mały.
@export_range(0, 8) var multishot_level: int = 0
const MAX_MULTISHOT_LEVEL := 8
## Rozmiar nowego pocisku, zanim kolejne ulepszenie go powiększy (0.5 = połowa)
@export var small_projectile_scale: float = 0.5
## Odstęp w stopniach między pociskami
@export var spread_angle: float = 15.0

var can_fire: bool = true

func _process(_delta: float) -> void:
	# Nasłuchiwanie klawisza strzału 
	if Input.is_action_pressed("shoot") and can_fire:
		shoot()

func get_projectile_count() -> int:
	# Poziom 1-2 -> 2 pociski, 3-4 -> 3, 5-6 -> 4, 7-8 -> 5
	return 1 + int(ceil(multishot_level / 2.0))

func shoot() -> void:
	if not projectile_scene: 
		print("Wskazówka: Zapomniałeś przypisać 'projectile_scene' w Inspektorze WeaponComponent!")
		return
	
	can_fire = false
	
	var projectile_count = get_projectile_count()
	var newest_is_small = multishot_level % 2 == 1
	
	for i in range(projectile_count):
		var projectile = projectile_scene.instantiate()
		
		# Dodajemy łatkę grupy z poprzedniego kroku (żeby asteroidy wybuchały)
		projectile.add_to_group("projectiles")
		
		projectile.global_position = global_position
		
		# --- MATEMATYKA KĄTÓW (Rozstawienie pocisków) ---
		# Główny pocisk leci zawsze prosto, kolejne na zmianę w prawo i w lewo:
		# mnożniki dla i = 0, 1, 2, 3, 4 wynoszą 0, +1, -1, +2, -2
		var offset_multiplier = 0
		if i > 0:
			var step = int((i + 1) / 2.0)
			offset_multiplier = step if i % 2 == 1 else -step
		
		var angle_offset = deg_to_rad(spread_angle) * offset_multiplier
		
		# Finalny kąt to rotacja statku + nasze wyliczone odchylenie
		var final_rotation = global_rotation + angle_offset
		
		projectile.rotation = final_rotation
		var size = projectile_size
		if newest_is_small and i == projectile_count - 1:
			size *= small_projectile_scale
		projectile.scale = Vector2.ONE * size
		
		# Nadajemy prędkość w wyliczonym kierunku
		if "speed" in projectile:
			projectile.speed = projectile_speed
		if "velocity" in projectile:
			projectile.velocity = Vector2.RIGHT.rotated(final_rotation) * projectile_speed
		
		# Dodajemy pocisk do gry
		get_tree().root.add_child(projectile)
	
	# COOLDOWN
	await get_tree().create_timer(fire_rate).timeout
	can_fire = true
