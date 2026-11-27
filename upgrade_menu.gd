extends Control

@export var ship: RigidBody2D 

func _ready() -> void:
	# Statystyki: zapisujemy każde wybrane ulepszenie pod nazwą z przycisku
	for button in $Panel.get_children():
		if button is Button:
			button.pressed.connect(func(): RunStats.record_upgrade(button.text))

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
		var sprite = ship.get_node("Sprite2D")
		var collision = ship.get_node("CollisionShape2D")
		
		if sprite and collision:
			# Zabezpieczenie limitu
			if sprite.scale.x > 0.2:
				
				# Współczynnik zmniejszenia. 0.9
				var shrink_factor = Vector2(0.9, 0.9)
				
				# Mnożymy skalę obu obiektów
				sprite.scale *= shrink_factor
				collision.scale *= shrink_factor
				
				var weapon = ship.get_node("WeaponComponent")
				if weapon:
					# Przysuwamy miejsce wystrzału bliżej środka statku 
					weapon.position *= shrink_factor
				
				print("Zmniejszono statek! Nowa skala grafiki: ", sprite.scale)
			else:
				print("Statek jest już maksymalnie mały!")
				
	toggle_menu()

func _on_xp_pressed() -> void:
	if ship:
		# Szukamy bezpiecznie komponentu ExperienceComponent na statku
		var xp_comp = ship.get_node_or_null("ExperienceComponent")
		
		if xp_comp:
			# Sprawdzamy, czy komponent ma już zmienną odpowiadającą za mnożnik
			if "xp_multiplier" in xp_comp:
				xp_comp.xp_multiplier += 0.2  # Zwiększamy zysk o 20%
				print("Ulepszono zysk XP! Nowy mnożnik: x", xp_comp.xp_multiplier)
				
	toggle_menu()


func _on_firerate_pressed() -> void:
	if ship:
		var shooter_comp = ship.get_node_or_null("ShooterComponent")
		if shooter_comp:
			# Zmniejszamy czas między strzałami o 0.04 sekundy.
			# max(0.05, ...) to zabezpieczenie, żeby broń nie strzelała nieskończenie szybko (crash gry).
			shooter_comp.fire_rate = max(0.05, shooter_comp.fire_rate - 0.06)
			print("Szybkostrzelność zwiększona! Nowy cooldown: ", shooter_comp.fire_rate, "s")
	toggle_menu()


func _on_bullet_size_pressed() -> void:
	if ship:
		var shooter_comp = ship.get_node_or_null("ShooterComponent")
		if shooter_comp:
			# Zwiększamy skalę pocisku o 25% przy każdym kliknięciu
			shooter_comp.projectile_size += 0.25
			print("Rozmiar pocisku zwiększony! Aktualna skala: ", shooter_comp.projectile_size)
	toggle_menu()
	

func _on_bullet_speed_pressed() -> void:
	if ship:
		var shooter_comp = ship.get_node_or_null("ShooterComponent")
		if shooter_comp:
			# Dodajemy 150 do prędkości lotu pocisku
			shooter_comp.projectile_speed += 150.0
			print("Prędkość pocisku zwiększona! Nowa prędkość: ", shooter_comp.projectile_speed)
	toggle_menu()


func _on_multi_shot_pressed() -> void:
	if ship:
		var shooter_comp = ship.get_node_or_null("ShooterComponent")
		if shooter_comp:
			# Twój skrypt ma ograniczenie @export_range(1, 5), więc limitujemy ulepszenie do max 5 pocisków
			if shooter_comp.projectile_count < 5:
				shooter_comp.projectile_count += 1
				print("Multishot ulepszony! Liczba pocisków wystrzeliwanych naraz: ", shooter_comp.projectile_count)
			else:
				print("Osiągnięto maksymalny poziom Multishot (5)!")
	toggle_menu()
	

func _on_shield_pressed() -> void:
	if ship:
		var shield = ship.get_node_or_null("ShieldUpgrade")
		if shield:
			if not shield.is_unlocked:
				# POZIOM 1: Odblokowanie tarczy
				shield.is_unlocked = true
				shield.visible = true
				print("Tarcza odblokowana!")
			else:
				# KOLEJNE POZIOMY: Zwiększamy prędkość obrotu tarczy o 50%
				shield.rotation_speed *= 1.5
				print("Tarcza kręci się szybciej! Nowa prędkość: ", shield.rotation_speed)
				
	toggle_menu()
