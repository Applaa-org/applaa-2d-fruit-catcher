extends Node

signal score_changed(new_score: int)
signal lives_changed(new_lives: int)
signal level_changed(new_level: int)
signal combo_changed(combo_count: int)
signal powerup_activated(powerup_name: String, duration: float)

var score: int = 0
var lives: int = 3
var current_level: int = 1
var high_score: int = 0
var combo_count: int = 0
var combo_timer: float = 0.0
var active_powerups: Dictionary = {}
var score_multiplier: float = 1.0

func _ready():
	load_high_score()

func add_score(points: int):
	var final_points = int(points * score_multiplier)
	score += final_points
	score_changed.emit(score)
	
	if combo_timer > 0:
		combo_count += 1
		final_points = int(final_points * 1.5)
	else:
		combo_count = 1
	
	combo_timer = 2.0
	combo_changed.emit(combo_count)
	
	if score > high_score:
		high_score = score
		save_high_score()

func lose_life():
	lives -= 1
	lives_changed.emit(lives)
	if lives <= 0:
		get_tree().change_scene_to_file("res://scenes/DefeatScreen.tscn")

func reset_game():
	score = 0
	lives = 3
	current_level = 1
	combo_count = 0
	combo_timer = 0.0
	active_powerups.clear()
	score_multiplier = 1.0
	score_changed.emit(score)
	lives_changed.emit(lives)
	level_changed.emit(current_level)
	combo_changed.emit(combo_count)

func next_level():
	current_level += 1
	level_changed.emit(current_level)
	if current_level > 5:
		get_tree().change_scene_to_file("res://scenes/VictoryScreen.tscn")

func activate_powerup(powerup_name: String, duration: float):
	active_powerups[powerup_name] = duration
	powerup_activated.emit(powerup_name, duration)
	
	match powerup_name:
		"Magnet":
			print("Magnet activated!")
		"SlowTime":
			print("Slow Time activated!")
		"Shield":
			print("Shield activated!")
		"DoubleScore":
			score_multiplier = 2.0
			print("Double Score activated!")

func _process(delta):
	# Update combo timer
	if combo_timer > 0:
		combo_timer -= delta
		if combo_timer <= 0:
			combo_count = 0
			combo_changed.emit(combo_count)
	
	# Update powerup timers
	var powerups_to_remove = []
	for powerup in active_powerups:
		active_powerups[powerup] -= delta
		if active_powerups[powerup] <= 0:
			powerups_to_remove.append(powerup)
	
	for powerup in powerups_to_remove:
		active_powerups.erase(powerup)
		if powerup == "DoubleScore":
			score_multiplier = 1.0

func save_high_score():
	var file = FileAccess.open("user://high_score.save", FileAccess.WRITE)
	if file:
		file.store_var(high_score)
		file.close()

func load_high_score():
	var file = FileAccess.open("user://high_score.save", FileAccess.READ)
	if file:
		high_score = file.get_var()
		file.close()