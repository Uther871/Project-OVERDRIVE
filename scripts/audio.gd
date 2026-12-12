extends Node 

const bgm = preload("res://music/10 - Reason of the Itch(1).ogg")
const bullet_sfx = preload("res://music/gunshot_24(1).wav")
const enemy_sfx = preload("res://music/misc_16(1).wav")

var music = AudioStreamPlayer.new()
var calm = true

func _ready():
	add_child(music)
	music.stream = bgm
	music.finished.connect(music.play)
	update_music(false)
	music.play()

	Game.player_shot.connect(_on_shoot)
	Game.combat_changed.connect(_on_combat_changed)
	Game.enemy_died.connect(_on_enemy_died)
	
func _on_shoot():
	play_sfx(bullet_sfx, randf_range(0.92, 1.08), Balance.sfx_volume - 4)
	
func _on_enemy_died(pos):
	var p = AudioStreamPlayer2D.new()
	get_tree().current_scene.add_child(p)
	p.global_position = pos
	p.stream = enemy_sfx
	p.pitch_scale = randf_range(0.85, 1.15)
	p.volume_db = Balance.sfx_volume
	p.max_distance = 350.0
	p.panning_strength = 1.5
	p.finished.connect(p.queue_free)
	p.play()
	
func _on_combat_changed(active):
	calm = not active
	update_music(Crank.in_overdrive())
	
func update_music(overdrive):
	var target = Balance.music_volume + (Balance.calm_extra if calm else 0)
	create_tween().tween_property(music, "volume_db", target, 0.4)
	music.pitch_scale = 1.06 if overdrive else 1.0
	
func play_sfx(stream, pitch = 1.0, vol = Balance.sfx_volume):
	var p = AudioStreamPlayer.new()
	add_child(p)
	p.stream = stream
	p.pitch_scale = pitch
	p.volume_db = vol
	p.finished.connect(p.queue_free)
	p.play()
