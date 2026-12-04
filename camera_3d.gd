extends Camera3D

var rotating := false
@export var sensitivity = 0.005
@export var pitch_smoothing = 15.0
var target_pitch = 0.0

var camera_speed = 3

@onready var camera_pivot: Node3D = get_parent() as Node3D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	target_pitch = camera_pivot.rotation.x


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	mouse_movement(delta)
	var blend := 1.0 - exp(-pitch_smoothing * delta)
	camera_pivot.rotation.x = lerp_angle(
		camera_pivot.rotation.x,
		target_pitch,
		blend
	)

func mouse_movement(delta):
	var camera_basis = get_parent().global_transform.basis
	
	
	if Input.is_action_just_pressed("mouse_scroll_down") and position.y < 0.6:
		position.y += 0.1
		position.z += 0.3
		camera_speed += 0.2
	if Input.is_action_just_pressed("mouse_scroll_up") and position.y > 0.2:
		position.y -= 0.1
		position.z -= 0.3
		camera_speed -= 0.2
		
	var forward = -camera_basis.z
	forward.y = 0
	forward = forward.normalized()

	var right = camera_basis.x
	right.y = 0
	right = right.normalized()
	
	if Input.is_action_pressed("right"):
		get_parent().global_position += right * camera_speed * delta
	if Input.is_action_pressed("left"):
		get_parent().global_position -= right * camera_speed * delta
	if Input.is_action_pressed("backward"):
		get_parent().global_position -= forward * camera_speed * delta
	if Input.is_action_pressed("forward"):
		get_parent().global_position += forward * camera_speed * delta

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and rotating == true:
		get_parent().rotate_y(-event.relative.x * sensitivity)
		
		target_pitch -= event.screen_relative.y * sensitivity
		target_pitch = clamp(
			target_pitch,
			deg_to_rad(-75),
			deg_to_rad(-15)
		)


	if Input.is_action_just_pressed("middle_mouse"):
		rotating = true
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif Input.is_action_just_released("middle_mouse"):
		rotating = false
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	
