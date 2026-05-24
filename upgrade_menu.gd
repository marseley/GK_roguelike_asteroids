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

func _on_button_pressed():
	if ship:
		ship.engine_power += 200
		print("Moc silnika zwiększona! Nowa moc: ", ship.engine_power)
	toggle_menu()
