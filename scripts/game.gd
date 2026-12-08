extends Node

signal hp_changed(value)
signal died

var hp = 0
var max_hp = Balance.player_max_hp

func reset():
	max_hp = Balance.player_max_hp
	hp = max_hp
	hp_changed.emit(hp)

func take_damage(amount):
	if hp <= 0:
		return
	hp = max(hp - amount, 0)
	hp_changed.emit(hp)
	if hp == 0:
		died.emit()
