extends Node3D
class_name BaseWeapon

var is_ready = true
var is_reloading = false 

@export var weapon_name: String
@export var type: String
@export var damage: float
@export var cycle_time: float
@export var ammo_capacity: int
@export var ammo_magazine: int
@export var ammo_reserve: int
@export var reload_time: float
@export var zoom_amount: float

@export var anim_name: String
@onready var anim_player = $AnimationPlayer


func _init(newAnim := 'anim') -> void:
	anim_name = newAnim

func shoot(shooting_anim, idle_anim, timer, shoot_sound):
	if is_ready == false:
		#await get_tree().create_timer(5).timeout
		#anim_player.play(idle_anim)
		pass
	elif ammo_magazine > 0:
		anim_player.stop()
		ammo_magazine -= 1
		anim_player.play(shooting_anim)
		is_ready = false
		timer.start(cycle_time)
		shoot_sound.play(cycle_time)
		print_debug(ammo_reserve, " / ", ammo_magazine)
		
func _on_timer_timeout() -> void:
	is_ready = true

func reload(reload_anim, idle_anim):
	is_reloading = true
	if ammo_magazine == ammo_capacity or is_reloading == false:
		pass
	elif is_reloading == true:
		anim_player.play(reload_anim)
		ammo_reserve -= (ammo_capacity - ammo_magazine)
		ammo_magazine = ammo_capacity
	
