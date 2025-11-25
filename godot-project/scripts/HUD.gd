extends Control

@onready var score_label = $TopBar/ScoreLabel
@onready var lives_label = $TopBar/LivesLabel
@onready var level_label = $TopBar/LevelLabel
@onready var combo_label = $TopBar/ComboLabel
@onready var powerup_container = $TopBar/PowerUpContainer

func _ready():
	Global.score_changed.connect(_on_score_changed)
	Global.lives_changed.connect(_on_lives_changed)
	Global.level_changed.connect(_on_level_changed)
	Global.combo_changed.connect(_on_combo_changed)
	Global.powerup_activated.connect(_on_powerup_activated)
	
	# Initial update
	_on_score_changed(Global.score)
	_on_lives_changed(Global.lives)
	_on_level_changed(Global.current_level)
	_on_combo_changed(Global.combo_count)

func _on_score_changed(new_score: int):
	score_label.text = "Score: %d" % new_score

func _on_lives_changed(new_lives: int):
	lives_label.text = "Lives: %d" % new_lives

func _on_level_changed(new_level: int):
	level_label.text = "Level: %d" % new_level

func _on_combo_changed(combo_count: int):
	if combo_count > 1:
		combo_label.text = "Combo x%d!" % combo_count
		combo_label.show()
	else:
		combo_label.hide()

func _on_powerup_activated(powerup_name: String, duration: float):
	var powerup_icon = preload("res://scenes/PowerUpIcon.tscn").instantiate()
	powerup_container.add_child(powerup_icon)
	powerup_icon.setup(powerup_name, duration)