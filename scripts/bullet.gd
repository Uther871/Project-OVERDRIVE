extends Area2D

var velocity = Vector2.ZERO
var damage = 0
var hostile = false
var lifetime = Balance.bullet_lifetime
var dead = false

@onready var sprite = $Sprite2D

func _ready():
	body_entered.connect(on_body_entered)

func configure(direction, is_hostile, dmg):
	hostile = is_hostile
	damage = dmg
	if hostile:
		velocity = direction.normalized() * Balance.ebullet_speed
		lifetime = Balance.ebullet_lifetime
		sprite.modulate = Color("ff6bb5")
	else:
		velocity = direction.normalized() * Balance.bullet_speed
		lifetime = Balance.bullet_lifetime
		sprite.modulate = Color("ffe66d")
	set_collision_mask_value(2, hostile)
	set_collision_mask_value(3, not hostile)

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
		body.take_damage(damage)
	elif body.is_in_group("player"):
		body.take_damage(damage, velocity.normalized())
	queue_free()
