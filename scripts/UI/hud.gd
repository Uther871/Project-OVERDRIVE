extends CanvasLayer

@onready var hpbar: Label = $hpbar
@onready var restart: TextureRect = $restart

func _ready():
	restart.hide()
	Game.died.connect(_on_game_died)
	
func _on_game_died():
	restart.show()
