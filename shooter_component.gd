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
## Ilość pocisków wystrzeliwanych naraz
@export_range(1, 5) var projectile_count: int = 1
## Odstęp w stopniach między pociskami (domyślnie 10)
@export var spread_angle: float = 10.0

var can_fire: bool = true

func _process(_delta: float) -> void:
	# Nasłuchiwanie klawisza strzału 
	if Input.is_action_pressed("shoot") and can_fire:
		shoot()

func shoot() -> void:
	if not projectile_scene: 
		print("Wskazówka: Zapomniałeś przypisać 'projectile_scene' w Inspektorze WeaponComponent!")
		return
	
	can_fire = false
	
	# Pętla generująca tyle pocisków, ile wynosi 'projectile_count'
	for i in range(projectile_count):
		var projectile = projectile_scene.instantiate()
		
		# Dodajemy łatkę grupy z poprzedniego kroku (żeby asteroidy wybuchały)
		projectile.add_to_group("projectiles")
		
		projectile.global_position = global_position
		
		# --- MATEMATYKA KĄTÓW (Rozstawienie pocisków) ---
		# Obliczamy mnożnik dla każdego pocisku, aby wyśrodkować rozrzut.
		# np. dla 3 pocisków mnożniki wyniosą: -1, 0, 1
		# np. dla 2 pocisków mnożniki wyniosą: -0.5, 0.5
		var offset_multiplier = i - (projectile_count - 1) / 2.0
		
		# Mnożymy mnożnik przez nasze 10 stopni (zamienione na radiany)
		var angle_offset = deg_to_rad(spread_angle) * offset_multiplier
		
		# Finalny kąt to rotacja statku + nasze wyliczone odchylenie
		var final_rotation = global_rotation + angle_offset
		
		projectile.rotation = final_rotation
		projectile.scale = Vector2.ONE * projectile_size
		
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
