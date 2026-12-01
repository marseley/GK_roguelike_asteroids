extends Node2D

@export var rotation_speed: float = 3.0  # Jak szybko kręci się tarcza
@export var is_unlocked: bool = false   # Na start tarcza może być zablokowana

func _ready() -> void:
	# Ukrywamy lub pokazujemy tarczę na start w zależności od tego, czy jest odblokowana
	visible = is_unlocked
	# Wrogowie (UFO, myśliwce, rój) są na warstwie 2 – tarcza musi ją wykrywać
	$Area2D.collision_mask |= 2

func _process(delta: float) -> void:
	if not is_unlocked:
		return
		
	# Magia krazenia = obracamy rodzica
	rotation += rotation_speed * delta

func _on_area_2d_area_entered(area: Area2D) -> void:
	if not is_unlocked:
		return
		
	# Asteroidy, wrogowie i pociski UFO mają metodę explode()
	if area.has_method("explode"):
		# Obliczamy kierunek odepchnięcia odłamków (od statku na zewnątrz)
		var push_direction = (area.global_position - global_position).normalized()
		var fake_velocity = push_direction * 300.0 # Nadajemy im prędkość rozlotu
		
		# Rozwalamy obiekt!
		area.explode(fake_velocity)
