extends Node3D


var mission_coordinates
var distance_to_mission

@export var flight_height = 0.2
@export var flight_speed = 1

signal av_arrived

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func fly_to(mission_position: Vector3, floating_value):
	var direction = mission_position - global_position
	direction.y = 0.0
	
	
	if direction.length_squared() == 0.0:
		return
		
	var takeoff_position = global_position
	var target_yaw = atan2(-direction.x, -direction.z)
	var yaw_difference = wrapf(target_yaw - global_rotation.y, -PI, PI)
	var final_yaw = global_rotation.y + yaw_difference
	
	var takeoff_target = takeoff_position + floating_value
	var flight_target = mission_position + Vector3.UP * flight_height
	var flight_time = global_position.distance_to(flight_target) / flight_speed
	
	var tween = create_tween()
	
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "global_position", takeoff_target, 2.5)
	tween.parallel().tween_property(self, "global_rotation:y", final_yaw, flight_time)
	
	tween.chain()

	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)

	tween.tween_property(self, "global_position", flight_target, flight_time)

	tween.chain()
	
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)

	tween.tween_property(self, "global_position", flight_target - floating_value - Vector3(0, flight_height, 0), 2.5)
	await tween.finished
	
	av_arrived.emit()	
	
