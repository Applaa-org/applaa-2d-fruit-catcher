extends RigidBody2D

@export var fruit_type: String = "Apple"
@export var points: int = 10
@export var speed: float = 150.0

@onready var sprite = $Sprite2D
@onready var collision_shape = $CollisionShape2D
@onready var area = $Area2D
@onready var visible_notifier = $VisibleOnScreenNotifier2D

var is_hazard: bool = false
var damage: int = 0

func _ready():
	# Set fruit properties based on type
	match fruit_type:
		"Apple":
			points = 10
			speed = 150.0
		"Orange":
			points = 15
			speed = 180.0
		"Grape":
			points = 20
			speed = 200.0
		"Watermelon":
			points = 30
			speed = 120.0
		"GoldenApple":
			points = 50
			speed = 160.0
		"Bomb":
			is_hazard = true
			damage = 1
			speed = 180.0
		"RottenFruit":
			is_hazard = true
			damage = 1
			speed = 150.0
	
	# Set initial velocity
	linear_velocity = Vector2(0, speed)
	
	# Connect signals
	if area:
		area.body_entered.connect(_on_body_entered)
	
	if visible_notifier:
		visible_notifier.screen_exited.connect(_on_screen_exited)
	
	print("Fruit created: ", fruit_type, " at ", position)

func _on_body_entered(body):
	print("Fruit collision with: ", body.name)
	if body.name == "Player":
		if is_hazard:
			if not Global.active_powerups.has("Shield"):
				Global.lose_life()
			else:
				Global.add_score(5) # Bonus for blocking with shield
		else:
			Global.add_score(points)
		
		# Create catch effect
		create_catch_effect()
		queue_free()

func create_catch_effect():
	var effect_scene = preload("res://scenes/CatchEffect.tscn")
	if ResourceLoader.exists(effect_scene.resource_path):
		var effect = effect_scene.instantiate()
		get_tree().current_scene.add_child(effect)
		effect.global_position = global_position

func _on_screen_exited():
	# Fruit fell off screen
	if not is_hazard:
		Global.lose_life()
	queue_free()