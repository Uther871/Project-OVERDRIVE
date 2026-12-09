class_name Balance
extends RefCounted

const player_max_hp = 100
const player_speed = 96
const player_accel = 2600
const player_friction = 2200
const player_knock = 300
const player_fire_interval = 0.5
const i_frames = 0.65
const bullet_damage = 3
const bullet_speed = 620
const bullet_lifetime = 1
const altar_after = 1.25          
const altar_price = 20
const pickup_heal = 4

const enemies = {
	"Doctor": {"hp": 50,  "speed": 48, "radius": 18, "contact": 20, "drops": 3, "knock": 140},
	"guard":     {"hp": 100, "speed": 78,  "radius": 22, "contact": 15, "drops": 5, "knock": 100},
	"boss":      {"hp": 2000, "speed": 66,  "radius": 52, "contact": 100, "drops": 0, "knock": 0.0},
}
const touch_cooldown = 1.5
const ebullet_speed = 120
const ebullet_lifetime = 1.5
const spawn_delay = 0.55
const guard_bullet_damage = 15
const guard_fire_interval = 2

const bbullet_damage = 20
const boss_projectile_volley = 3
const boss_volleys_per_burst = 3
const boss_voley_interval = 1
const boss_brust_pause = 3
const bose_spread = 0.35

const music_volume = -6
const sfx_volume = -3
const calm_extra = -10
