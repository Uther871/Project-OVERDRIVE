extends Node2D

func _ready():
	Game.reset()
	Game.died.connect(_on_game_died)
	
func _on_game_died():
	print("Сасі")
