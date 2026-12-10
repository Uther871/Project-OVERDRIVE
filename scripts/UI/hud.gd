extends CanvasLayer

@onready var bar = $ProgressBar
@onready var hpbar: Label = $hpbar
@onready var restart: TextureRect = $restart

func _ready():
	restart.hide()
	Game.died.connect(_on_game_died)
	Game.hp_changed.connect(_on_hp_changed)
	
func _on_game_died():
	restart.show()
	
func _on_hp_changed(value):	
	hpbar.text = "HP: " + str(value)
	bar.max_value = Game.max_hp
	bar.value = value
	
	
