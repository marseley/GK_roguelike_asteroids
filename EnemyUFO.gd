extends Area2D

@export var bullet_scene: PackedScene
## Ile XP dostaje gracz za zniszczenie
@export var xp_reward: int = 60
@export var speed: float = 120.0
@export var preferred_distance: float = 280.0
@export var fire_interval: float = 2.5
@export var bullet_speed: float = 350.0

var player: Node2D
var time_passed: float = 0.0
var shoot_timer: float = 1.5
var is_charging: bool = false

func _ready() -> void:
	add_to_group("asteroids")
	area_entered.connect(_on_area_entered)
	body_entered.connect(_on_body_entered)
	
	# Wróg znajduje się na Warstwie 2 (Wrogowie)
	collision_layer = 2
	# Wróg wykrywa kolizje TYLKO z Warstwą 1 (Gracz i Pociski gracza)
	collision_mask = 1

func _process(delta: float) -> void:
	if not is_instance_valid(player): return
	
	time_passed += delta
	var to_player = player.global_position - global_position
	var dist = to_player.length()
	var dir_to_player = to_player.normalized()
	
	# Wektor prostopadły do gracza (ruch po okręgu + sinusoida)
	var tangent = Vector2(-dir_to_player.y, dir_to_player.x)
	var move_dir = tangent * sin(time_passed * 2.5)
	
	# Utrzymywanie dystansu operacyjnego
	if dist > preferred_distance + 30.0:
		move_dir += dir_to_player
	elif dist < preferred_distance - 30.0:
		move_dir -= dir_to_player
		
	position += move_dir.normalized() * speed * delta
	
	# Pętla ataku (ładowanie -> błysk -> strzał)
	shoot_timer -= delta
	if shoot_timer <= 0.4 and not is_charging:
		is_charging = true
		modulate = Color(2.0, 2.0, 2.0) # Czytelny błysk ostrzegawczy
		
	if shoot_timer <= 0.0:
		_shoot()
		modulate = Color(1, 1, 1)
		is_charging = false
		shoot_timer = fire_interval

func _shoot() -> void:
	if not bullet_scene or not is_instance_valid(player): return
	var bullet = bullet_scene.instantiate()
	bullet.global_position = global_position
	var aim_dir = (player.global_position - global_position).normalized()
	bullet.velocity = aim_dir * bullet_speed
	bullet.rotation = aim_dir.angle()
	get_parent().add_child(bullet)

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
		body.die("UFO")

func freeze() -> void:
	set_process(false)
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)
