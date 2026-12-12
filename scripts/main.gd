extends Node2D

const rooms = [
	preload("res://scenes/lvl/room.tscn"),
	preload("res://scenes/lvl/room2.tscn"),
	preload("res://scenes/lvl/room3.tscn"),
	preload("res://scenes/lvl/room4.tscn"),
]

const boss_room = preload("res://scenes/lvl/boss_room.tscn")
const dirs = [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]

@onready var current_room = $"current_room"
@onready var player = $player
@onready var bullets = $bullets

var dead = false
var map = {}
var current_pos = Vector2i.ZERO
var room_node = null


func generate_map():
	map.clear()
	var coords = [Vector2i.ZERO]
	while coords.size() < 6:
		var next = coords.pick_random() + dirs.pick_random()
		if not coords.has(next) and count_neighbors(next, coords) <= 1:
			coords.append(next)
			
	coords.sort_custom(func(a, b): return (abs(a.x) + abs(a.y)) < (abs(b.x) + abs(b.y)))
	var boss_pos = coords[-1] if randf() < 0.5 else coords[-2]
	var pool = rooms.duplicate()
	pool.shuffle()
	
	for c in coords:
		if c == Vector2i.ZERO:
			map[c] = {"scene":rooms[0], "cleaned": true}
		elif c == boss_pos:
			map[c] = {"scene": boss_room, "cleaned": false}
		else:
			if pool.is_empty():
				pool = rooms.duplicate()
				pool.shuffle()
			map[c]={"scene": pool.pop_front(), "cleaned": false}
			
func count_neighbors(pos, coords):
	var n = 0
	for d in dirs:
		if coords.has(pos + d):
			n += 1
	return n

func get_open_dirs(pos):
	var res = []
	for d in dirs:
		if map.has(pos + d):
			res.append(d)
	return res
	


func _ready():
	Game.reset()
	Game.died.connect(_on_game_died)
	generate_map()
	load_room(Vector2i.ZERO, Vector2i.ZERO)
	
func _on_game_died():
	await get_tree().create_timer(0.5).timeout
	dead = true

func load_room(pos, enter_dir):
	for child in current_room.get_children():
		current_room.remove_child(child)
		child.queue_free()
	if room_node != null and room_node.enemies_alive <= 0:
		map[current_pos]["cleaned"] = true
	for child in current_room.get_children():
		child.queue_free()
	for b in bullets.get_children():
		b.queue_free()
		
	current_pos = pos
	var data = map[pos]
	room_node = data["scene"].instantiate()
	room_node.setup(get_open_dirs(pos), data["cleaned"])
	current_room.add_child(room_node)
	room_node.exited.connect(_on_room_exited)
	player.global_position = room_node.get_spawn_position(enter_dir)
	

	
func _on_room_exited(exit_dir):
	var next_pos = current_pos + exit_dir
	if map.has(next_pos):
		load_room.call_deferred(next_pos, -exit_dir)
	
func _unhandled_input(event):
	if dead and event.is_action_pressed("restart"):
		get_tree().reload_current_scene()
