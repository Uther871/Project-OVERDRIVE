extends Node

signal changed(lvl, overdrive)

const levels = [
	{},
	{"speed": 1, "dps": 2, "hp_drain": 0.0, "dmg": 20, "drop": 7},
	{"speed": 1.1, "dps": 2, "hp_drain": 0.0, "dmg": 30, "drop": 6},
	{"speed": 1.2, "dps": 2, "hp_drain": 0.0, "dmg": 40, "drop": 6},
	{"speed": 1.3, "dps": 2, "hp_drain": 0.0, "dmg": 50, "drop": 6},
	{"speed": 1.4, "dps": 2, "hp_drain": 0.0, "dmg": 65, "drop": 5},
	{"speed": 1.5, "dps": 3, "hp_drain": 0.0, "dmg": 80, "drop": 5},
	{"speed": 1.6, "dps": 3, "hp_drain": 0.0, "dmg": 100, "drop": 4},
	{"speed": 2, "dps": 5, "hp_drain": 1, "dmg": 120, "drop": 3},
	{"speed": 2.3, "dps": 7, "hp_drain": 3, "dmg": 145, "drop": 3},
	{"speed": 2.6, "dps": 8, "hp_drain": 5, "dmg": 175, "drop": 3},
	{"speed": 3, "dps": 10, "hp_drain": 10, "dmg": 0.0, "drop": 3}
]

var lvl = 1 
var current_dmg = 0.0
var idle_time = 0.0
var drain_buffer = 0.0
var heal_dmg = 0.0

func reset(): 
	lvl =1
	current_dmg = 0.0
	idle_time = 0.0
	drain_buffer = 0.0
	heal_dmg = 0.0
	changed.emit(lvl, false)
	
func in_overdrive():
	return lvl >= 8
	
func get_speed():
	return levels[lvl]["speed"]
	
func get_cooldown():
	return 1.0/levels[lvl]["dps"]
	
func add_damage(amount):
	if Game.hp <= 0:
		return 
	idle_time = 0.0
	
	heal_dmg += amount 
	if heal_dmg >= 5:
		var hp_add = int(heal_dmg / 5)
		heal_dmg -= hp_add * 5
		Game.heal(hp_add)
		
	if lvl < 11:
		current_dmg += amount 
		while lvl < 11 and current_dmg >= levels[lvl]["dmg"]:
			current_dmg -= levels[lvl]["dmg"]
			lvl += 1
			changed.emit(lvl, in_overdrive())
		
		
func exit_overdrive():
	if lvl >= 8:
		lvl =7 
		current_dmg = 0
		idle_time= 0
		drain_buffer = 0
		changed.emit(lvl, false)
		
func _process(delta):
	if Game.hp <= 0:
		return
	
	var drain = levels[lvl]["hp_drain"]
	if drain > 0:
		drain_buffer += drain * delta
		if drain_buffer>= 1:
			var ticks = int(drain_buffer)
			drain_buffer -= ticks
			Game.take_damage(ticks)
			if Game.hp <= 0:
				return
	else:
		drain_buffer = 0
			
	var drop = levels[lvl]["drop"]
	if lvl > 1 and drop > 0:
		idle_time += delta
		if idle_time >= drop:
			idle_time = 0
			current_dmg = 0
			lvl -= 1
			changed.emit(lvl, in_overdrive())
			
			
		
		
	


	
