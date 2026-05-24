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
		print("Krecenie zwiekszone")
	toggle_menu()


func _on_power_pressed() -> void:
	if ship:
		ship.engine_power += 200
		print("Moc silnika zwiększona! Nowa moc: ", ship.engine_power)
	toggle_menu()


func _on_size_pressed() -> void:
	if ship:
		# Zmniejszamy skalę statku o 0.1 (np. z 1.0 na 0.9)
		# Używamy Vector2(0.1, 0.1), aby zmniejszyć proporcjonalnie
		ship.scale -= Vector2(0.1, 0.1) 
		
		# Zabezpieczenie, żeby statek nie zniknął (nie stał się ujemny)
		if ship.scale.x < 0.2:
			ship.scale = Vector2(0.2, 0.2)
			
		print("Nowa skala statku: ", ship.scale)
	toggle_menu()


func _on_xp_pressed() -> void:
	pass # Replace with function body.
