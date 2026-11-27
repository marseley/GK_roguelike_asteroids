extends Node
## Autoload "RunStats" – statystyki przeżywalności do playtestów.
## Przeżywa przeładowanie sceny (klawisz 4), więc pamięta wszystkie podejścia z jednej sesji.
## Każde podejście jest też dopisywane do pliku user://playtest_stats.json

signal run_ended(run: Dictionary)

const SAVE_PATH := "user://playtest_stats.json"

## Wszystkie zakończone podejścia z tej sesji
var runs: Array[Dictionary] = []

# --- Bieżące podejście ---
var wave: int = 0
var time_alive: float = 0.0
var upgrades: Dictionary = {}
var is_running: bool = false

func start_run() -> void:
	wave = 0
	time_alive = 0.0
	upgrades = {}
	is_running = true

func _process(delta: float) -> void:
	# Autoload jest pauzowalny, więc czas w menu ulepszeń się nie liczy
	if is_running:
		time_alive += delta

func set_wave(wave_number: int) -> void:
	wave = wave_number

func record_upgrade(upgrade_name: String) -> void:
	upgrades[upgrade_name] = upgrades.get(upgrade_name, 0) + 1

func end_run(killer: String, level: int) -> void:
	if not is_running:
		return
	is_running = false

	var run := {
		"attempt": runs.size() + 1,
		"date": Time.get_datetime_string_from_system(),
		"wave": wave,
		"time_seconds": snappedf(time_alive, 0.1),
		"level": level,
		"killer": killer,
		"upgrades": upgrades.duplicate(),
	}
	runs.append(run)
	_save_run(run)
	print("STATYSTYKI PODEJŚCIA: ", run)
	run_ended.emit(run)

func summary_text() -> String:
	var run: Dictionary = runs[-1]
	var lines: PackedStringArray = [
		"KONIEC GRY",
		"",
		"Fala: %d" % run.wave,
		"Czas przeżycia: %s" % _format_time(run.time_seconds),
		"Poziom: %d" % run.level,
		"Co cię zabiło: %s" % run.killer,
		"Ulepszenia: %s" % _format_upgrades(run.upgrades),
		"",
		"Wszystkie podejścia:",
	]
	for r in runs:
		lines.append("#%d   fala %d   %s   %s" % [r.attempt, r.wave, _format_time(r.time_seconds), r.killer])
	lines.append("")
	lines.append("Zrób screenshot do ankiety")
	lines.append("Naciśnij 4, aby zagrać ponownie")
	return "\n".join(lines)

func _format_time(seconds: float) -> String:
	var s := int(seconds)
	return "%d:%02d" % [s / 60, s % 60]

func _format_upgrades(ups: Dictionary) -> String:
	if ups.is_empty():
		return "brak"
	var parts: PackedStringArray = []
	for key in ups:
		parts.append("%s x%d" % [key, ups[key]])
	return ", ".join(parts)

func _save_run(run: Dictionary) -> void:
	var all_runs: Array = []
	if FileAccess.file_exists(SAVE_PATH):
		var existing = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
		if existing is Array:
			all_runs = existing
	all_runs.append(run)
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(all_runs, "  "))
