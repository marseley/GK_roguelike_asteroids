extends Marker2D

@export_category("Scena Pocisku")
## Tutaj przeciągnij plik sceny pocisku (np. Projectile.tscn) z panelu plików
@export var projectile_scene: PackedScene

@export_category("Statystyki Broni")
## Szybkostrzelność 
@export var fire_rate: float = 0.25
## Prędkość lotu pocisku
@export var projectile_speed: float = 500.0
## Rozmiar pocisku 
@export var projectile_size: float = 1.0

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
	
	# Tworzymy pocisk
	var projectile = projectile_scene.instantiate()
	
	# USTAWIANIE POZYCJI I ROTACJI
	projectile.global_position = global_position
	projectile.rotation = global_rotation
	
	# SKALOWANIE 
	projectile.scale = Vector2.ONE * projectile_size
	
	# PRZEKAZYWANIE PRĘDKOŚCI I WSPÓŁRZĘDNYCH RUCHU
	if "speed" in projectile:
		projectile.speed = projectile_speed
	if "velocity" in projectile:
		projectile.velocity = Vector2.RIGHT.rotated(global_rotation) * projectile_speed
	
	# Dodajemy pocisk do głównego drzewa gry 
	get_tree().root.add_child(projectile)
	
	# COOLDOWN
	await get_tree().create_timer(fire_rate).timeout
	can_fire = true
