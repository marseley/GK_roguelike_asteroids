extends Control

@export var ship: RigidBody2D 

func _input(event):
	if event.is_action_pressed("upgrade_menu"):
		toggle_menu()

func toggle_menu():
	# Zmieniamy widoczność menu
	visible = !visible
	
	# Pauzujemy lub wznawiamy grę
	get_tree().paused = visible
	
	# Opcjonalnie: zarządzanie kursorem
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if visible else Input.MOUSE_MODE_HIDDEN

func _on_spin_pressed():
	if ship:
		ship.spin_power += 200
		print("Krecenie zwiekszone!. Nowe kręcenie: ", ship.spin_power)
	toggle_menu()


func _on_power_pressed() -> void:
	if ship:
		ship.engine_power += 200
		print("Moc silnika zwiększona! Nowa moc: ", ship.engine_power)
	toggle_menu()


func _on_size_pressed() -> void:
	if ship:
		# 1. Pobieramy obecną skalę ze Sprite2D zamiast z RigidBody
		var sprite = ship.get_node("Sprite2D")
		var collision = ship.get_node("CollisionShape2D")
		
		if sprite and collision:
			var current_scale = sprite.scale
			
			# Zabezpieczenie, żeby statek nie stał się za mały
			if current_scale.x > 0.2:
				# Zmniejszamy o 0.1
				var new_scale = current_scale - Vector2(0.1, 0.1)
				
				# 2. Skalujemy Sprite i CollisionShape osobno!
				sprite.scale = new_scale
				collision.scale = new_scale
				
				print("Nowa skala statku: ", new_scale)
			else:
				print("Statek jest już maksymalnie mały!")
				
	toggle_menu()


func _on_xp_pressed() -> void:
	pass # Replace with function body.
