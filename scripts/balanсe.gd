extends RefCounted

#ворлд
const room_scale := 0.5

#грАвець
const player_speed := 100
const player_accel := 2600
const player_friction := 2200
const player_knock :=  300
const altar_after := 1.25
const bullet_damage :=15 
const bullet_speed := 620 
const bullet_lifetime := 1
const bullet_spadok := 0.50
const i_frames := 0.65
const pickup_heal := 4
const altar_price := 20

#воріженьки
const enemies := {
	"scientist": {"hp": 50,  "speed": 105.0, "radius": 18.0, "contact": 20, "drops": 3, "knock": 140.0},
	"guard":     {"hp": 100, "speed": 78.0,  "radius": 22.0, "contact": 15, "drops": 5, "knock": 100.0},
	"boss":      {"hp": 500, "speed": 66.0,  "radius": 52.0, "contact": 20, "drops": 0, "knock": 0.0},
}

const ebullet_speed := 240 
const ebullet_lifetime := 1.5 
const spawn_delay := 0.55
const guard_bullet_damage := 15
const guard_fire_interval := 1.0/3.0

#босий 
const bbullet_damage := 20
const boss_projectile_volley := 3
const boss_volleys_per_burst  := 3
const boss_voley_interval := 1 
const boss_brust_pause := 3
const bose_spread := 0.35

#аудіо
const music_volume := -6
const sfx_volume := -3
const calm_extra := -10
