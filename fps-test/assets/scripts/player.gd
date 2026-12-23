extends CharacterBody3D

const WALK_SPEED = 5.0
const SPRINT_SPEED = 8.0
const CROUCH_SPEED = 3.0
const JUMP_VELOCITY = 6.5

var speed = WALK_SPEED
var isCrouching = false
var isAiming = false

@onready var head = $Head
@onready var standing = $StandingShape
@onready var crouching = $CrouchingShape
@onready var ceiling_check = $CheckCeiling

func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_CONFINED
	crouching.disabled = true
	add_to_group("player")

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta * 2

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Handle Crouch and Speed States
	_handle_state()

	var input_dir := Input.get_vector("left", "right", "up", "down")
	var direction = (head.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	var lerp_val = 9.0 if is_on_floor() else 4.0
	
	if input_dir:
		velocity.x = lerp(velocity.x, direction.x * speed, delta * lerp_val)
		velocity.z = lerp(velocity.z, direction.z * speed, delta * lerp_val)
	else:
		velocity.x = lerp(velocity.x, -direction.x * speed, delta * lerp_val * 0.7)
		velocity.z = lerp(velocity.z, -direction.z * speed, delta * lerp_val * 0.7)
		
	if Input.is_action_pressed("aim"):
		velocity.x = 0.0
		velocity.z = 0.0
		
	move_and_slide()

func _handle_state():
	if Input.is_action_pressed("crouch"):
		_set_crouch(true)
	elif not ceiling_check.is_colliding():
		_set_crouch(false)
		
	if Input.is_action_pressed("sprint") and not isCrouching:
		speed = SPRINT_SPEED
	elif isCrouching:
		speed = CROUCH_SPEED
	else:
		speed = WALK_SPEED

func _set_crouch(state: bool):
	isCrouching = state
	standing.disabled = state
	crouching.disabled = !state
