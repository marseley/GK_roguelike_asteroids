extends Area2D

# Te zmienne zostaną nadpisane przez WeaponComponent 
var speed: float = 0.0
var velocity: Vector2 = Vector2.ZERO

func _ready() -> void:
	# Automatyczne usuwanie pocisku po 3 sekundach
	await get_tree().create_timer(3.0).timeout
	queue_free()

func _process(delta: float) -> void:
	# RUCH
	position += velocity * delta
