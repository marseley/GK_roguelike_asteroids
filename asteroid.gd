extends Area2D

@export var speed: float = 150.0

var velocity: Vector2 = Vector2.ZERO

func _ready() -> void:
	# losowy kąt startowy
	var random_angle = randf_range(0, TAU)
	rotation = random_angle
	# Zamieniamy kąt na wektor kierunku i mnożymy przez prędkość
	velocity = Vector2.RIGHT.rotated(random_angle) * speed
	
	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	position += velocity * delta
	_handle_screen_wrapping()
	
	

func _handle_screen_wrapping() -> void:
	var screen_size = get_viewport_rect().size
	if position.x < 0: position.x = screen_size.x
	elif position.x > screen_size.x: position.x = 0
	
	if position.y < 0: position.y = screen_size.y
	elif position.y > screen_size.y: position.y = 0
	
func _on_body_entered(body: Node2D) -> void:
	# --- KOLIZJA ZE STATKIEM ---
	if body.name == "Ship":
		print("BUM! Asteroida uderzyła w statek!")
		
