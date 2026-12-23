extends BaseWeapon

@onready var idle_anim = $AnimationPlayer
var ammo_shot = 0
var can_shoot = true

@onready var cycle_timer = $ArmsRig/CycleTime

func _ready() -> void:
	pass
	idle_anim.play("TAO_idle")
	type = "smg"
	damage = 19.0
	ammo_capacity = 30
	ammo_magazine = ammo_capacity
	ammo_reserve = 250
	cycle_time = 0.1
	zoom_amount = 50.0 #Also Used to rotate the gun while aiming

func _process(delta: float) -> void:
	if can_shoot == true:
		if Input.is_action_pressed("shoot"):
			shoot("TAO_Shoot", "TAO_idle", $ArmsRig/Timer, $ArmsRig/AudioStreamPlayer3D)
			
	if Input.is_action_just_pressed("reload"):
		reload("TAO_ReloadLight", "TAO_idle")
		can_shoot = false
		await get_tree().create_timer(1.666).timeout
		can_shoot = true
		ammo_shot = 0
