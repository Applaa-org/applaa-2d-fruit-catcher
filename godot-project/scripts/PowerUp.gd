extends Area2D

@export var powerup_type: String = "Magnet"
@export var duration: float = 5.0

@onready var sprite = $Sprite2D
@onready var collision_shape = $CollisionShape2D

func _ready():
	body_entered.connect(_on_body_entered)
	linear_velocity = Vector2(0, 100.0)

func _on_body_entered(body):
	if body.name == "Player":
		Global.activate_powerup(powerup_type, duration)
		create_pickup_effect()
		queue_free()

func create_pickup_effect():
	var effect = preload("res://scenes/PowerUpEffect.tscn").instantiate()
	get_tree().current_scene.add_child(effect)
	effect.global_position = global_position