extends Control

@onready var start_button = $VBoxContainer/StartButton
@onready var high_score_label = $VBoxContainer/HighScoreLabel
@onready var instructions_label = $VBoxContainer/InstructionsLabel

func _ready():
	start_button.pressed.connect(_on_start_pressed)
	high_score_label.text = "High Score: %d" % Global.high_score
	
	instructions_label.text = """
	How to Play:
	• Use A/D or Arrow Keys to move the basket
	• Catch falling fruits to earn points
	• Avoid bombs and rotten fruits
	• Collect power-ups for special abilities
	• Reach the target score to advance levels
	
	Power-ups:
	• Magnet: Auto-collect fruits
	• Slow Time: Slow falling speed
	• Shield: Block one bomb
	• Double Score: 2x points for 10 seconds
	"""

func _on_start_pressed():
	Global.reset_game()
	get_tree().change_scene_to_file("res://scenes/Main.tscn")

func _on_close_pressed():
	get_tree().quit()