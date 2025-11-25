extends Node2D

@onready var player = $Player
@onready var fruit_spawn_timer = $FruitSpawnTimer
@onready var powerup_spawn_timer = $PowerUpSpawnTimer
@onready var hud = $HUD
@onready var background = $ParallaxBackground

var level_data: Dictionary
var spawn_rate: float = 2.0
var speed_multiplier: float = 1.0

func _ready():
	print("Main scene ready")
	
	# Verify player exists
	if not player:
		print("ERROR: Player not found!")
		return
	
	print("Player found at: ", player.position)
	
	# Load level data
	load_level(Global.current_level)
	
	# Connect timer signals
	fruit_spawn_timer.timeout.connect(_spawn_fruit)
	powerup_spawn_timer.timeout.connect(_spawn_powerup)
	
	# Start timers
	fruit_spawn_timer.start()
	powerup_spawn_timer.start()

func load_level(level_num: int):
	var level_file = FileAccess.open("res://game_spec.json", FileAccess.READ)
	if level_file:
		var json_string = level_file.get_as_text()
		level_file.close()
		var json = JSON.new()
		var parse_result = json.parse(json_string)
		if parse_result == OK:
			var game_data = json.data
			if level_num <= game_data.levels.size():
				level_data = game_data.levels[level_num - 1]
				spawn_rate = level_data.spawn_rate
				speed_multiplier = level_data.speed_multiplier
				fruit_spawn_timer.wait_time = spawn_rate
				print("Level ", level_num, " loaded: ", level_data)

func _spawn_fruit():
	var fruit_scene = preload("res://scenes/Fruit.tscn")
	var fruit = fruit_scene.instantiate()
	
	# Random fruit type
	var fruit_types = ["Apple", "Orange", "Grape", "Watermelon", "GoldenApple", "Bomb", "RottenFruit"]
	var weights = [30, 25, 20, 15, 5, 3, 2] # Rarity weights
	var selected_type = fruit_types[weighted_random(weights)]
	
	fruit.fruit_type = selected_type
	fruit.speed *= speed_multiplier
	
	# Random spawn position
	var spawn_x = randf_range(50, get_viewport().get_visible_rect().size.x - 50)
	fruit.position = Vector2(spawn_x, -50)
	
	add_child(fruit)
	print("Spawned fruit: ", selected_type, " at ", fruit.position)

func _spawn_powerup():
	if randf() < 0.3: # 30% chance
		var powerup_scene = preload("res://scenes/PowerUp.tscn")
		var powerup = powerup_scene.instantiate()
		
		var powerup_types = ["Magnet", "SlowTime", "Shield", "DoubleScore"]
		powerup.powerup_type = powerup_types[randi() % powerup_types.size()]
		
		var spawn_x = randf_range(50, get_viewport().get_visible_rect().size.x - 50)
		powerup.position = Vector2(spawn_x, -50)
		
		add_child(powerup)
		print("Spawned powerup: ", powerup.powerup_type)

func weighted_random(weights):
	var total = 0
	for w in weights:
		total += w
	
	var random = randf() * total
	var current = 0
	for i in range(weights.size()):
		current += weights[i]
		if random <= current:
			return i
	return weights.size() - 1

func _process(delta):
	# Check win condition
	if level_data and Global.score >= level_data.target_score:
		Global.next_level()