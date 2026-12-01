extends Area2D

@export var speed: float = 450.0
## Ile XP dostaje gracz za zniszczenie
@export var xp_reward: int = 15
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
		explode()

## Zniszczenie wroga (pocisk gracza lub tarcza) – daje XP graczowi
func explode(_hit_velocity: Vector2 = Vector2.ZERO) -> void:
	# Dwa trafienia w jednej klatce nie mogą dać XP podwójnie
	if is_queued_for_deletion(): return
	var player_ship = get_tree().get_first_node_in_group("player")
	if player_ship:
		var xp_comp = player_ship.get_node_or_null("ExperienceComponent")
		if xp_comp:
			xp_comp.add_xp(xp_reward)
	queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Ship" and body.has_method("die"):
		body.die("Zielony myśliwiec")

func freeze() -> void:
	velocity = Vector2.ZERO
	set_process(false)
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)
