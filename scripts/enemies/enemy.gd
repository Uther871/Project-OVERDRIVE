extends CharacterBody2D

@onready var sprite = $AnimatedSprite2D

var kind = "scientist"
var hp = 0
var speed = 0.0
var radius = 0.0
var contact_damage = 0
var touch_time = 0.0

func setup(new_kind):
	kind = new_kind
	var stats = Balance.enemies[kind]
	hp = stats["hp"]
	speed = stats["speed"]
	radius = stats["radius"]
	contact_damage = stats["contact"]

func _ready():
	add_to_group("enemy")

func _physics_process(delta):
	var player = get_tree().get_first_node_in_group("player")
	if player == null:
		return
	var dir = global_position.direction_to(player.global_position)
	var dist = global_position.distance_to(player.global_position)
	match kind:
		"scientist":
			velocity = dir * speed
		"guard":
			pass
		"boss":
			pass
	move_and_slide()
	touch_time -= delta
	if dist < radius + Balance.player_radius and touch_time <= 0.0:
		player.take_damage(contact_damage, dir)
		touch_time = Balance.touch_cooldown

func take_damage(amount):
	if hp <= 0:
		return
	hp -= amount
	if hp <= 0:
		queue_free()
