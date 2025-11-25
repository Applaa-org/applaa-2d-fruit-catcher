extends Control

@onready var icon_label = $IconLabel
@onready var timer_label = $TimerLabel
@onready var progress_bar = $ProgressBar

var powerup_name: String
var duration: float

func setup(name: String, time: float):
	powerup_name = name
	duration = time
	
	icon_label.text = get_powerup_icon(name)
	timer_label.text = "%.1f" % time
	progress_bar.max_value = time
	progress_bar.value = time
	
	# Start timer
	var timer = get_tree().create_timer(1.0)
	timer.timeout.connect(_update_timer)
	
func get_powerup_icon(name: String) -> String:
	match name:
		"Magnet":
			return "🧲"
		"SlowTime":
			return "⏰"
		"Shield":
			return "🛡️"
		"DoubleScore":
			return "x2"
		_:
			return "?"

func _update_timer():
	duration -= 1.0
	timer_label.text = "%.1f" % duration
	progress_bar.value = duration
	
	if duration > 0:
		var timer = get_tree().create_timer(1.0)
		timer.timeout.connect(_update_timer)
	else:
		queue_free()