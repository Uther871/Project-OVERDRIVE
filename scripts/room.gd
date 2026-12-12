extends Node2D

signal exited(dir)

@onready var doors = $doors
@onready var spawn_point = $SpawnPoint
@onready var exit = $exit
@onready var walls = $walls

var enemies_alive = 0
var exiting = false
var open_dirs = []
var empty=false 
var can_exit = false

func setup(dirs, is_empty):
	open_dirs = dirs
	empty = is_empty


func _ready():
	exit.body_entered.connect(_on_exit_body_entered)
	seal_unused_doors()
	for node in get_tree().get_nodes_in_group("enemy"):
		if is_ancestor_of(node):
			if empty:
				node.queue_free()
			else:
				node.died.connect(_on_enemy_died)
				enemies_alive += 1
	set_doors_locked(enemies_alive > 0)
	await get_tree().create_timer(0.15).timeout
	can_exit = true

func seal_unused_doors():
	for cell in doors.get_used_cells():
		var dir = cell_dir(cell)
		if dir != Vector2i.ZERO and not open_dirs.has(dir):
			walls.set_cell(cell, doors.get_cell_source_id(cell), doors.get_cell_atlas_coords(cell))
	for shape in exit.get_children():
		if not open_dirs.has(pos_dir(shape.position)):
			shape.disabled = true
	for shape in exit.get_children():
		var dir = pos_dir(shape.position)
		if dir == Vector2i.RIGHT:
			shape.position.x -= 6
		if not open_dirs.has(dir):
			shape.disabled = true


func cell_dir(cell):
	if cell.y < -5: return Vector2i.UP
	if cell.y > 0: return Vector2i.DOWN
	if cell.x < -5: return Vector2i.LEFT
	return Vector2i.RIGHT if cell.x > 5 else Vector2i.ZERO

func pos_dir(pos):
	var diff = pos - Vector2(8, -56)
	if abs(diff.x) > abs(diff.y) * 1.5:
		return Vector2i.RIGHT if diff.x > 0 else Vector2i.LEFT
	return Vector2i.DOWN if diff.y > 0 else Vector2i.UP

func set_doors_locked(locked):
	doors.enabled = locked 
	exit.set_deferred("monitoring", not locked)
	Game.combat_changed.emit(locked)

func _on_enemy_died(_kind, _pos):
	enemies_alive -= 1
	if enemies_alive <= 0:
		set_doors_locked(false)
		Crank.exit_overdrive()

func get_spawn_position(enter_dir = Vector2i.ZERO):
	match enter_dir:
		Vector2i.UP: return Vector2(8, -118)
		Vector2i.DOWN: return Vector2(8, 22)
		Vector2i.LEFT: return Vector2(-175, -56)
		Vector2i.RIGHT: return Vector2(190, -56)
	return spawn_point.global_position


func _on_exit_body_entered(body):
	if exiting or not can_exit:
		return
	if body.is_in_group("player"):
		exiting = true
		exited.emit(pos_dir(body.global_position))
