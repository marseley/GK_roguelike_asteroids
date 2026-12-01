extends Area2D

var velocity: Vector2 = Vector2.ZERO
var lifetime: float = 4.0


func _ready() -> void:
	add_to_group("asteroids") # Dzięki temu zamraża się po śmierci gracza
	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	position += velocity * delta
	lifetime -= delta
	if lifetime <= 0:
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Ship" and body.has_method("die"):
		body.die("Pocisk UFO")
		queue_free()

## Wywoływane przez tarczę gracza
func explode(_hit_velocity: Vector2 = Vector2.ZERO) -> void:
	queue_free()

func freeze() -> void:
	velocity = Vector2.ZERO
	set_process(false)
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)
