extends Camera3D

var rotating := false
var sensitivity = 0.005
var camera_speed = 3

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	mouse_movement(delta)

func mouse_movement(delta):
	var camera_basis = get_parent().global_transform.basis
	
	
	if Input.is_action_just_pressed("mouse_scroll_up") and position.y < 1.6:
		position.y += 0.1
	if Input.is_action_just_pressed("mouse_scroll_down") and position.y > 0.2:
		position.y -= 0.1
		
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

	if Input.is_action_just_pressed("middle_mouse"):
		rotating = true
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif Input.is_action_just_released("middle_mouse"):
		rotating = false
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	
