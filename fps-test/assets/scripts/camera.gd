extends Camera3D

# --- SETTINGS ---
const SENSITIVITY = 0.003
const BASE_FOV = 68.0
const CHANGE_FOV = 1.5
const BOB_FREQ = 2.0
const BOB_RESET_SPEED = 8.0
const CROUCH_CAMERA_HEIGHT = 0.5 
const WEAPON_LERP_SPEED = 10.0

@export var cam_rotation_amount : float = 0.02
@export var weapon_sway_amount : float = 5
@export var weapon_rotation_amount : float = 1

# --- NODES ---
@onready var player = get_owner() # Assumes Camera is a child of the Player
@onready var head = get_parent()
@onready var crosshair = get_owner().get_child(6).get_child(0).get_child(0)
@onready var weapon_holder = $WeaponHolder
@onready var initial_camera_pos = position
@onready var weapon = $WeaponHolder.get_child(0)
@onready var bullet_ray = $BulletRay

# --- INTERNAL VARS ---
var t_bob = 0.0
var def_weapon_holder_pos: Vector3
var def_weapon_rotation_pos: Vector3
var mouse_input_x = 0.0
var mouse_input_y = 0.0
var pitch = 0.0
var default_weapon_rot: Vector3 = Vector3.ZERO

# --- GOLDENEYE BOB SETTINGS ---
const BOB_SPEED = 2.0      # How fast the "steps" are
const BOB_V_AMP = 0.01     # Vertical intensity
const BOB_H_AMP = 0.01     # Horizontal intensity
const BOB_R_AMP = 0.02     # Roll

var bob_timer = 0.0

func _ready():
	def_weapon_holder_pos = weapon_holder.position

func _unhandled_input(event):
	if event is InputEventMouseMotion:
		mouse_input_x = event.relative.x
		mouse_input_y = event.relative.y
		
		if Input.is_action_pressed("aim"):
			return
		# Rotate the Head (Parent) for Y, Camera for X
		head.rotate_y(-event.relative.x * SENSITIVITY)
		
		pitch -= event.relative.y * SENSITIVITY
		# Clamp the pitch variable immediately
		pitch = clamp(pitch, deg_to_rad(-90), deg_to_rad(90))
		rotation.x = pitch
		
		
func _process(delta):
	var screen_size = get_viewport().get_visible_rect().size
	var velocity = player.velocity
	var is_on_floor = player.is_on_floor()
	var speed_len = velocity.length()
	var input_dir = Input.get_vector("left", "right", "up", "down")
		
	# --- FOV LOGIC ---
	var target_fov = BASE_FOV
	if Input.is_action_pressed("aim"):
		player.isAiming = true
		var mouse_pos = crosshair.position
		target_fov = weapon.zoom_amount
		camera_bob_idle(float("%.3f" % velocity.length()), 0.04, 0.005, delta)
		weapon_holder.rotation.y = (screen_size.x/2 - mouse_pos.x-screen_size.x/2)*(weapon.zoom_amount/(screen_size.x/2)*delta*0.9)
		weapon_holder.rotation.x = (screen_size.y/2 - mouse_pos.y-screen_size.y/2)*(weapon.zoom_amount/(screen_size.y/2)*delta*0.3) #FIX THE HOLDER ROTATION
	else:
		player.isAiming = false
		_weapon_tilt(mouse_input_x, mouse_input_y, delta)
		target_fov = 75.0
		
	# removed due to a bug. Ion wanna fix it
	#if Input.is_action_pressed("sprint") and not player.isCrouching:
		#target_fov = BASE_FOV + (CHANGE_FOV * clamp(speed_len, 0.5, 16.0))
	#elif Input.is_action_pressed("sprint") and Input.is_action_pressed("aim"):
		#target_fov = weapon.zoom_amount
	
	# --- LEAN FUNCTION ---
	var head_tilt_amount = 3.0
	if Input.is_action_pressed("aim"):
		if Input.is_action_pressed("right"):
			position.x = lerp(position.x, position.x + head_tilt_amount, delta * 3)
			rotation.x = pitch
		elif Input.is_action_pressed("left"):
			position.x = lerp(position.x, position.x - head_tilt_amount, delta * 3)
			rotation.x = pitch
		
	print_debug(position.x, " ", pitch)
		
	fov = lerp(fov, target_fov, delta * 3.0)

	# --- CROUCH HEIGHT ---
	var target_height = initial_camera_pos.y
	if player.isCrouching:
		target_height = CROUCH_CAMERA_HEIGHT
	position.y = lerp(position.y, target_height, delta * 10.0)
	
	# --- HEAD BOBBING ---
	if speed_len > 0.1 and is_on_floor:
		t_bob += delta * speed_len
		var bob_offset = sin(t_bob * BOB_FREQ) * 0.01
		position.y += bob_offset
	else:
		position.x = lerp(position.x, initial_camera_pos.x, delta * BOB_RESET_SPEED)
		position.z = lerp(position.z, initial_camera_pos.z, delta * BOB_RESET_SPEED)

	# --- TILT & SWAY ---
	_cam_tilt(input_dir.x, delta)
	_weapon_bob(speed_len, is_on_floor, delta)
	camera_bob_idle(float("%.3f" % velocity.length()), 0.02, 0.005, delta)
	camera_bob(float("%.2f" % velocity.length()), delta, input_dir != Vector2.ZERO)
	# Reset mouse input accumulation
	mouse_input_x = lerp(mouse_input_x, 0.0, delta * 1.0)
	mouse_input_y = lerp(mouse_input_y, 0.0, delta * 1.0)

func _cam_tilt(input_x, delta):
	rotation.z = lerp(rotation.z, -input_x * cam_rotation_amount, delta * 3)

func _weapon_tilt(input_x, input_y, delta):
	weapon_holder.rotation.y = lerp(weapon_holder.rotation.y, -input_x * (cam_rotation_amount/5), delta * 3)
	weapon_holder.rotation.x = lerp(weapon_holder.rotation.x, -input_y * (cam_rotation_amount/5), delta * 3)
	bullet_ray.rotation.y = lerp(bullet_ray.rotation.y, -input_x * (cam_rotation_amount/5), delta * 3)
	bullet_ray.rotation.x = lerp(bullet_ray.rotation.x, -input_y * (cam_rotation_amount/5), delta * 3)

func _weapon_bob(vel, is_on_floor, delta):
	if vel > 0 and is_on_floor:
		var bob_amount : float = 0.002
		var bob_freq : float = 0.01
		weapon_holder.position.y = lerp(weapon_holder.position.y, def_weapon_holder_pos.y + sin(Time.get_ticks_msec() * bob_freq) * bob_amount * vel, 10 * delta)
		weapon_holder.position.x = lerp(weapon_holder.position.x, def_weapon_holder_pos.x + sin(Time.get_ticks_msec() * bob_freq * 0.5) * bob_amount * vel, 10 * delta)
	else:
		weapon_holder.position.y = lerp(weapon_holder.position.y, def_weapon_holder_pos.y, 5 * delta)
		weapon_holder.position.x = lerp(weapon_holder.position.x, def_weapon_holder_pos.x, 5 * delta)
		
func camera_bob_idle(vel: float, bob_amount: float, bob_freq: float, delta):
	if vel < 0.1:
		rotation.y = lerp(rotation.y, rotation.y + randf_range(-1.0, 1.0) * delta + sin(Time.get_ticks_msec() * bob_freq) * bob_amount, 0.6 * delta)
		rotation.x = lerp(rotation.x, rotation.x + randf_range(-1.0, 1.0) * delta + cos(Time.get_ticks_msec() * bob_freq * 0.5) * bob_amount, 0.6 * delta)

func camera_bob(vel: float, delta: float, has_input: bool):
	var speed_factor = clamp(vel / 5.0, 0.0, 1.5) 
	
	if vel > 0.1 and player.is_on_floor():
		bob_timer += delta * vel * BOB_SPEED
		
		var target_h = sin(bob_timer * 0.5) * BOB_H_AMP * speed_factor
		var target_v = sin(bob_timer) * BOB_V_AMP * speed_factor
		var target_r = sin(bob_timer * 0.5) * BOB_R_AMP * speed_factor
		
		rotation.x = lerp(rotation.x, pitch + target_v, delta * 3.0)
		rotation.y = lerp(rotation.y, target_h, delta * 3.0)
		rotation.z = lerp(rotation.z, target_r, delta * 3.0)
		
	elif !has_input:
		bob_timer = 0.0
		rotation.x = lerp(rotation.x, pitch, delta * 10.0)
		rotation.y = lerp(rotation.y, 0.0, delta * 10.0)
		rotation.z = lerp(rotation.z, 0.0, delta * 10.0)

#func head_tilt(delta):
	#if player:
		#if player.isAiming == true:
			#player.speed = clamp(0.0, 0.0, 0.0)
		#else:
			#pass
