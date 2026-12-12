extends Camera2D

var power = 0

func _ready():
	Game.camera_shake.connect(_on_shake)
	
func _on_shake(amount):
	power = max(power, amount)
	
func _process(delta):
	if power > 0.1:
		offset = Vector2(randf_range(-power, power), randf_range(-power, power))
		power = lerp(power, 0.0, delta * 12.0)
	else:
		power = 0.0
		offset = Vector2.ZERO
