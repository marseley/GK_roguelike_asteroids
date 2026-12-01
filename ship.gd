extends RigidBody2D

@export var engine_power = 800
@export var spin_power = 10000
@export var upgrade_menu: Control

var thrust = Vector2.ZERO
var rotation_dir = 0
var is_dead = false

@onready var screensize = get_viewport_rect().size

func _ready() -> void:
	# Godot liczy bezwładność z kształtu kolizji (rośnie z promieniem do kwadratu).
	# Bez tego zmniejszanie statku przyspieszało obrót: przy 50% rozmiaru ~3,5x, przy 35% ~8x.
	# Ustawiamy na stałe bezwładność bazowego statku (koło: m * r^2 / 2), żeby "Rozmiar statku" zmieniał tylko hitbox.
	var shape = $CollisionShape2D.shape
	if shape is CircleShape2D:
		var r = shape.radius * $CollisionShape2D.scale.x
		inertia = mass * r * r / 2.0
		
func get_input():
	thrust = Vector2.ZERO
	if Input.is_action_pressed("thrust"):
		thrust = transform.x * engine_power
	rotation_dir = Input.get_axis("rotate_left", "rotate_right")
		
func _physics_process(_delta):
	get_input()
	constant_force = thrust
	constant_torque = rotation_dir * spin_power

func _integrate_forces(state):
	
	var xform = state.transform
	xform.origin.x = wrapf(xform.origin.x, 0, screensize.x)
	xform.origin.y = wrapf(xform.origin.y, 0, screensize.y)
	state.transform = xform
	
func die(killer: String = "Nieznane") -> void:
	# Kilka kolizji w jednej klatce nie może zapisać śmierci dwa razy
	if is_dead: return
	is_dead = true
	print("Gracz przegrał! Zabił go: ", killer)
	
	RunStats.end_run(killer, $ExperienceComponent.level)
	
	# ExperienceManager.lose_xp()
	
	# Wywołanie zatrzymania spawner
	get_tree().call_group("spawners", "stop_spawning")
	
	# Wywołanie zamrozenia asteroid
	get_tree().call_group("asteroids", "freeze")
	
	# Wywołanie zamrozenia pociskow
	get_tree().call_group("projectiles", "freeze")
	
	queue_free() 
