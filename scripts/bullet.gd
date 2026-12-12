extends Area2D

@onready var sprite = $Sprite2D
const noname_bullet = preload("res://assets/Noname_bullet.png")
const enemy_bullet = preload("res://assets/Enemy_bullet.png")


var velocity = Vector2.ZERO
var damage = 0
var hostile = false
var lifetime = Balance.bullet_lifetime
var dead = false

func _ready():
	body_entered.connect(on_body_entered)

func configure(direction, is_hostile, dmg):
	hostile = is_hostile
	damage = dmg
	if hostile:
		sprite.texture = enemy_bullet
		velocity = direction.normalized() * Balance.ebullet_speed
		lifetime = Balance.ebullet_lifetime
	else:
		velocity = direction.normalized() * Balance.bullet_speed
		lifetime = Balance.bullet_lifetime
		sprite.texture = noname_bullet
	set_collision_mask_value(2, hostile)
	set_collision_mask_value(3, not hostile)
	sprite.modulate = Color(1.6, 1.2, 1.2) if hostile else Color(1.5, 1.5, 1.5)

func _physics_process(delta):
	position += velocity * delta
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()

func on_body_entered(body):
	if dead:
		return
	dead = true
	if body.is_in_group("enemy"):
		body.take_damage(damage, velocity.normalized())
		Crank.add_damage(damage)
	elif body.is_in_group("player"):
		body.take_damage(damage, velocity.normalized())
	queue_free()
