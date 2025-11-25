extends Node

func _ready():
	# Set Global as autoload
	if not Engine.has_singleton("Global"):
		add_child(preload("res://scripts/Global.gd").new())
	
	# Load start screen
	get_tree().change_scene_to_file("res://scenes/StartScreen.tscn")