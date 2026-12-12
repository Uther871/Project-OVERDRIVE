extends CharacterBody2D

signal died(kind, pos)

const bullet_scene = preload("res://scenes/bullet.tscn")
const enemy_frames = {
	"Doctor": preload("res://assets/frames/Doctor.tres"),
	"guard": preload("res://assets/frames/guard.tres"),
	"boss": preload("res://assets/frames/boss.tres")
}

@export var frames: SpriteFrames
@onready var sprite = $AnimatedSprite2D
@onready var body_shape = $CollisionShape2D
@onready var hitbox = $hitbox
@onready var hitbox_shape = $hitbox/CollisionShape2D

@export var kind = ""
var hp = 0
var speed = 48
var radius = 0.0
var contact_damage = 0
var touch_time = 0.0
var spawn_time = Balance.spawn_delay
var shoot_time = 0.0
var volleys_left = 0
var guard_distance = 120.0
var knock = 0.0
var knock_vel = Vector2.ZERO

func setup(new_kind):
	kind = new_kind
	var stats = Balance.enemies[kind]
	knock = stats["knock"]
	hp = stats["hp"]
	speed = stats["speed"]
	radius = stats["radius"]
	contact_damage = stats["contact"]

func _ready():
	if frames != null:
		var found = enemy_frames.find_key(frames)
		if found != null:
			kind = found
	add_to_group("enemy")
	if kind == "":
		kind = "Doctor"
	setup(kind)
	if kind == "boss":
		Game.boss_hp_changed.emit(hp, Balance.enemies["boss"]["hp"])
	sprite.sprite_frames = enemy_frames[kind]
	sprite.play("idle")
	
	var body_circle = CircleShape2D.new()
	body_circle.radius = radius
	body_shape.shape = body_circle
	var hit_circle = CircleShape2D.new()
	hit_circle.radius = radius + 4
	hitbox_shape.shape = hit_circle
	sprite.modulate.a = 0.4

func _physics_process(delta):
	if Game.hp <= 0:
		return
	if spawn_time > 0.0:
		spawn_time -= delta
		if spawn_time <= 0.0:
			sprite.modulate.a = 1.0
		return
	var player = get_tree().get_first_node_in_group("player")
	if player == null:
		return
	var dir = global_position.direction_to(player.global_position)
	var dist = global_position.distance_to(player.global_position)
	match kind:
		"Doctor":
			velocity = dir * speed
		"guard":
			guard_behavior(delta, dir, dist)
		"boss":
			velocity = dir * speed
			boss_attack(delta, dir)
	knock_vel = knock_vel.move_toward(Vector2.ZERO, 900.0 * delta)
	velocity += knock_vel
	move_and_slide()
	animate(dir)
	touch_time -= delta
	if touch_time <= 0.0:
		for body in hitbox.get_overlapping_bodies():
			if body.is_in_group("player"):
				body.take_damage(contact_damage, global_position.direction_to(body.global_position))
				touch_time = Balance.touch_cooldown

func guard_behavior(delta, dir, dist):
	if dist > guard_distance + 10.0:
		velocity = dir * speed
	elif dist < guard_distance - 10.0:
		velocity = -dir * speed
	else:
		velocity = Vector2.ZERO
	shoot_time -= delta
	if shoot_time <= 0.0:
		shoot_bullet(dir, Balance.guard_bullet_damage)
		shoot_time = Balance.guard_fire_interval

func boss_attack(delta, dir):
	shoot_time -= delta
	if shoot_time > 0.0:
		return
	if volleys_left <= 0:
		volleys_left = Balance.boss_volleys_per_burst
	fire_fan(dir)
	volleys_left -= 1
	if volleys_left <= 0:
		shoot_time = Balance.boss_brust_pause
	else:
		shoot_time = Balance.boss_voley_interval

func fire_fan(dir):
	var count = Balance.boss_projectile_volley
	for i in count:
		var angle = (i - (count - 1) / 2.0) * Balance.bose_spread
		shoot_bullet(dir.rotated(angle), Balance.bbullet_damage)

func shoot_bullet(direction, damage):
	var bullet = bullet_scene.instantiate()
	get_tree().current_scene.get_node("bullets").add_child(bullet)
	bullet.global_position = global_position
	bullet.configure(direction, true, damage)

func animate(dir):
	sprite.flip_h = dir.x < 0
	var anim = "idle"
	if velocity.length() > 5.0:
		anim = "run"
	if sprite.sprite_frames != null and sprite.sprite_frames.has_animation(anim) and sprite.animation != anim:
		sprite.play(anim)

func take_damage(amount, push = Vector2.ZERO):
	if spawn_time> 0.0:
		return
	if hp <= 0:
		return
	hp -= amount
	knock_vel += push * knock
	Game.shake(2.5)
	if kind == "boss":
		Game.boss_hp_changed.emit(hp, Balance.enemies["boss"]["hp"])
	sprite.modulate = Color(1.5, 0.3, 0.3)
	create_tween().tween_property(sprite, "modulate", Color.WHITE, 0.1)
	if hp <= 0:
		Game.shake(6.0)
		Game.enemy_died.emit(global_position)
		died.emit(kind, global_position)
		queue_free()
