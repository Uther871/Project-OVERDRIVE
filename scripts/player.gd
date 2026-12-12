extends CharacterBody2D

const bullet_scene = preload("res://scenes/bullet.tscn")

@onready var sprite = $AnimatedSprite2D

var aim = Vector2.RIGHT
var fire_time = 0.0
var iframe_time= 0.0

func _ready():
	add_to_group("player")

func _physics_process(delta):
	if Game.hp <= 0: return
	move_player(delta)
	aim_at_mouse()
	animate()
	shoot(delta)
	tick_iframes(delta)

func move_player(delta):
	var dir = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if dir != Vector2.ZERO:
		velocity = velocity.move_toward(dir * Balance.player_speed * Crank.get_speed(), Balance.player_accel * delta)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, Balance.player_friction * delta)
	move_and_slide()

func aim_at_mouse():
	aim = (get_global_mouse_position() - global_position).normalized()
	sprite.flip_h = aim.x < 0

func animate():
	var anim = "idle"
	if velocity.length() > 5.0:
		anim = "run"
	if sprite.animation != anim:
		sprite.play(anim)

func shoot(delta):
	fire_time -= delta
	if Input.is_action_pressed("shoot") and fire_time <= 0.0:
		var bullet = bullet_scene.instantiate()
		get_parent().get_node("bullets").add_child(bullet)
		bullet.global_position = global_position + aim * 10
		bullet.configure(aim, false, Balance.bullet_damage)
		fire_time = Crank.get_cooldown()
		Game.player_shot.emit()
		Game.shake(1.5 if Crank.in_overdrive() else 0.5)
func take_damage(amount, push):
	if iframe_time > 0.0:
		return
	Game.shake(8.0)
	Game.take_damage(amount)
	iframe_time = Balance.i_frames
	velocity += push * Balance.player_knock

func tick_iframes(delta):
	if iframe_time > 0.0:
		iframe_time -= delta
		sprite.modulate.a = 0.4 if int(iframe_time * 20) % 2 == 0 else 1.0
	else:
		sprite.modulate.a = 1.0
