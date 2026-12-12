extends Node

signal hp_changed(value)
signal died
signal boss_hp_changed(value, max_val)
signal camera_shake(amount)
signal player_shot
signal combat_changed(active)
signal enemy_died(pos)


var hp = 0
var max_hp = Balance.player_max_hp

func reset():
	max_hp = Balance.player_max_hp
	hp = max_hp
	hp_changed.emit(hp)
	Crank.reset()
	
func shake(amount):
	camera_shake.emit(amount)

func take_damage(amount):
	if hp <= 0:
		return
	hp = max(hp - amount, 0)
	hp_changed.emit(hp)
	if hp == 0:
		died.emit()
		
func heal(amount):
	if hp <= 0:
		return
	hp = min(hp + amount, max_hp)
	hp_changed.emit(hp)
