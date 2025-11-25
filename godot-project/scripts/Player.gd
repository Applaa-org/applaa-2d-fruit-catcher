extends CharacterBody2D

const SPEED: float = 400.0
@onready var sprite = $Sprite2D
@onready var collision_shape = $CollisionShape2D

var screen_width: float
var magnet_active: bool = false
var shield_active: bool = false

func _ready():
	# Get screen width
	screen_width = get_viewport().get_visible_rect().size.x
	
	# Ensure sprite is visible
	if sprite:
		sprite.show()
	
	# Connect to powerup signals
	Global.powerup_activated.connect(_on_powerup_activated)
	
	print("Player initialized at position: ", position)

func _physics_process(delta):
	var direction = 0
	
	# Keyboard controls
	if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A):
		direction = -1
	elif Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D):
		direction = 1
	
	# Touch controls for mobile preview
	if Input.is_action_pressed("ui_left"):
		direction = -1
	elif Input.is_action_pressed("ui_right"):
		direction = 1
	
	velocity.x = direction * SPEED
	velocity.y = 0  # Ensure no vertical movement
	
	# Keep player on screen
	var half_width = 40  # Half of basket width
	if position.x < half_width:
		position.x = half_width
	elif position.x > screen_width - half_width:
		position.x = screen_width - half_width
	
	move_and_slide()

func _on_powerup_activated(powerup_name: String, duration: float):
	match powerup_name:
		"Magnet":
			magnet_active = true
			await get_tree().create_timer(duration).timeout
			magnet_active = false
		"Shield":
			shield_active = true
			await get_tree().create_timer(duration).timeout
			shield_active = false

func catch_fruit(fruit):
	if magnet_active:
		# Auto-collect effect
		var tween = create_tween()
		tween.tween_property(fruit, "global_position", global_position, 0.3)
		await tween.finished