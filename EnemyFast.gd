extends Area2D

@export var speed: float = 450.0
var velocity: Vector2 = Vector2.ZERO
var lifetime: float = 5.0 # Znika po opuszczeniu ekranu

func _ready() -> void:
	add_to_group("asteroids")
	area_entered.connect(_on_area_entered)
	body_entered.connect(_on_body_entered)
	
	# Wróg znajduje się na Warstwie 2 (Wrogowie)
	collision_layer = 2
	# Wróg wykrywa kolizje TYLKO z Warstwą 1 (Gracz i Pociski gracza)
	collision_mask = 1

func _process(delta: float) -> void:
	position += velocity * delta
	lifetime -= delta
	if lifetime <= 0:
		queue_free()

func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("projectiles"):
		area.queue_free()
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Ship" and body.has_method("die"):
		body.die("Zielony myśliwiec")

func freeze() -> void:
	velocity = Vector2.ZERO
	set_process(false)
	monitoring = false
	monitorable = false
