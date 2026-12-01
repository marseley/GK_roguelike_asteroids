extends Control

@export var ship: RigidBody2D 

## Limit mocy silnika: 2x bazowa (800) – prędkość maks. ~1450 px/s, przelot przez ekran ~1,3 s
const MAX_ENGINE_POWER := 1600.0
## Najmniejszy rozmiar statku względem startowego
const MIN_SHIP_SCALE := 0.5

func _ready() -> void:
	# Statystyki: zapisujemy każde wybrane ulepszenie pod nazwą z przycisku
	for button in find_children("*", "Button", true, false):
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
		# +15% na poziom (wcześniej +200 przy bazie 10000, czyli tylko +2%)
		ship.spin_power *= 1.15
		print("Krecenie zwiekszone!. Nowe kręcenie: ", ship.spin_power)
	toggle_menu()


func _on_power_pressed() -> void:
	if ship:
		ship.engine_power = min(ship.engine_power + 200, MAX_ENGINE_POWER)
		print("Moc silnika zwiększona! Nowa moc: ", ship.engine_power)
		if ship.engine_power >= MAX_ENGINE_POWER:
			%Power.disabled = true
	toggle_menu()


func _on_size_pressed() -> void:
	if ship:
		var sprite = ship.get_node("Sprite2D")
		var collision = ship.get_node("CollisionShape2D")
		
		if sprite and collision:
			# Zabezpieczenie limitu: minimum 50% rozmiaru startowego (skala kolizji startowo = 1)
			if collision.scale.x > MIN_SHIP_SCALE:
				
				# Zmniejszamy o 10%, ale nie poniżej limitu
				var new_scale = max(collision.scale.x * 0.9, MIN_SHIP_SCALE)
				var shrink_factor = Vector2.ONE * (new_scale / collision.scale.x)
				
				# Mnożymy skalę obu obiektów
				sprite.scale *= shrink_factor
				collision.scale *= shrink_factor
				
				var weapon = ship.get_node_or_null("ShooterComponent")
				if weapon:
					# Przysuwamy miejsce wystrzału bliżej środka statku 
					weapon.position *= shrink_factor
				
				print("Zmniejszono statek! Rozmiar względem startu: ", collision.scale.x)
				if collision.scale.x <= MIN_SHIP_SCALE:
					%Size.disabled = true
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
			# Cooldown x0.85 = każdy poziom daje stałe ~+18% strzałów na sekundę
			# (odejmowanie 0.06 s dawało +14% na starcie, a pod koniec ponad +100%).
			# max(0.05, ...) to zabezpieczenie, żeby broń nie strzelała nieskończenie szybko.
			shooter_comp.fire_rate = max(0.05, shooter_comp.fire_rate * 0.85)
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
			# Nieparzysty poziom dodaje mały pocisk, parzysty powiększa go do pełnego
			if shooter_comp.multishot_level < shooter_comp.MAX_MULTISHOT_LEVEL:
				shooter_comp.multishot_level += 1
				print("Multishot poziom ", shooter_comp.multishot_level, "! Pocisków naraz: ", shooter_comp.get_projectile_count())
				if shooter_comp.multishot_level >= shooter_comp.MAX_MULTISHOT_LEVEL:
					%MultiShot.disabled = true
			else:
				print("Osiągnięto maksymalny poziom Multishot!")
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
