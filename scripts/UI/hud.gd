extends CanvasLayer

@onready var crosshair = $Crosshair
@onready var fx = $OverdriveFX
@onready var boss_bar = $bossbar
@onready var restart: TextureRect = $restart
@onready var crank_bar = $Crankbar
@onready var bar = $Hpbox/ProgressBar

var crank_cells = []
var fx_power = 0.0
var fx_target = 0.0
var aim_scale = 1.0

func _process(delta):
	fx_power = lerp(fx_power, fx_target, delta * 4.0)
	fx.material.set_shader_parameter("intensity", fx_power)
	aim_scale = lerp(aim_scale, 1.0, delta * 14.0)
	crosshair.scale = Vector2.ONE * aim_scale
	crosshair.position = get_viewport().get_mouse_position()

func _on_player_shot():
	aim_scale = 1.45

func _ready():
	restart.hide()
	boss_bar.hide()
	crank_cells = crank_bar.get_children()
	Game.player_shot.connect(_on_player_shot)
	Game.hp_changed.connect(_on_hp_changed)
	Game.died.connect(_on_game_died)
	Crank.changed.connect(on_crank_changed)
	Game.boss_hp_changed.connect(_on_boss_hp_changed)
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	on_crank_changed(Crank.lvl, Crank.in_overdrive())
	_on_hp_changed(Game.hp)
	
func on_crank_changed(lvl, _overdrive):
	for i in crank_cells.size():
		if i < lvl:
			crank_cells[i].modulate.a = 1.0
		else: 
			crank_cells[i].modulate.a = 0.2 
	fx_target = clamp((lvl - 7) / 4.0, 0.0, 1.0) if _overdrive else 0.0
	crosshair.modulate = Color(1.6, 0.25, 0.25) if _overdrive else Color.WHITE

func _on_boss_hp_changed(value, max_val):
	if value <=0:
		boss_bar.hide()
		return 
	boss_bar.max_value = max_val
	boss_bar.value = value
	boss_bar.show()

func _on_game_died():
	restart.show()
	
func _on_hp_changed(value):	
	bar.max_value = Game.max_hp
	bar.value = value
	

	
