extends Area2D

# Te zmienne zostaną nadpisane przez WeaponComponent 
var speed: float = 0.0
var velocity: Vector2 = Vector2.ZERO

# Czas zycia pocisku
var lifetime: float = 3.0

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	# RUCH
	position += velocity * delta
	
	# Znikanie po 3 sekundach
	lifetime -= delta
	if lifetime <= 0:
		queue_free()

func freeze() -> void:
	# 1. Zerujemy wektor ruchu, aby pocisk natychmiast stanął w miejscu
	velocity = Vector2.ZERO
	
	# 2. Całkowicie wyłączamy funkcję _process(delta) dla pocisku.
	set_process(false)
	
	# 3. Wyłączamy kolizje
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)
