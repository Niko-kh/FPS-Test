extends CenterContainer

const EDGE_TURN_SPEED = 1.5
const EDGE_MARGIN = 50.0

@onready var crosshair_sprite = $Sprite2D
@onready var aim_pos = Vector2.ZERO
@onready var head = get_owner().get_child(2)
@onready var camera = get_owner().get_child(2).get_child(0)

func _ready() -> void:
	crosshair_sprite.visible = true

func _process(delta: float) -> void:
	var center = get_viewport().get_visible_rect().size/2
		
	if Input.is_action_pressed("aim"):
		camera.mouse_input_x = 0.0
		crosshair_sprite.visible = true
		Input.mouse_mode = Input.MOUSE_MODE_CONFINED_HIDDEN
		head.rotate_y(camera.mouse_input_x)
		
		var mouse_pos = get_local_mouse_position()
		#print(crosshair_sprite.position, " ", mouse_pos)
		var screen_size = get_viewport().get_visible_rect().size
		
		if mouse_pos.x >= screen_size.x/2 - EDGE_MARGIN:
			head.rotate_y(-EDGE_TURN_SPEED * delta)
		elif mouse_pos.x <= -screen_size.x/2 + EDGE_MARGIN:
			head.rotate_y(EDGE_TURN_SPEED * delta)
		
		if mouse_pos.y >= screen_size.y/2 - EDGE_MARGIN:
			camera.pitch += -EDGE_TURN_SPEED * delta
		elif mouse_pos.y <= -screen_size.y/2 + EDGE_MARGIN:
			camera.pitch -= -EDGE_TURN_SPEED * delta
			
		camera.pitch = clamp(camera.pitch, deg_to_rad(-90), deg_to_rad(90))
		
		crosshair_sprite.position.x = lerp(crosshair_sprite.position.x, mouse_pos.x, delta * 10)
		crosshair_sprite.position.y = lerp(crosshair_sprite.position.y, mouse_pos.y, delta * 10)
	else:
		crosshair_sprite.position.x = lerp(crosshair_sprite.position.x, camera.mouse_input_x, delta * 5)
		crosshair_sprite.position.y = lerp(crosshair_sprite.position.y, camera.mouse_input_y, delta * 5)
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
