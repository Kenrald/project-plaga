extends Node3D


var mission_coordinates
var distance_to_mission

@export var flight_height = 0.2
@export var flight_speed = 1
@export var takeoff_landing_time = 5
var pilot_experience: int
var pilot_experience_modifier: float

var av_stats: Dictionary
var av_speed
var av_maneuverability

var total_fly_time: int


signal av_arrived(fly_time)
signal av_returned()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	av_speed = av_stats["av_speed"]
	av_maneuverability = av_stats["av_maneuverability"]


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func fly_to(mission_position: Vector3, floating_value):
	var direction = mission_position - global_position
	direction.y = 0.0
	pilot_experience_modifier = float(pilot_experience) / 100
	
	if direction.length_squared() == 0.0:
		return
		
	var takeoff_position = global_position
	var target_yaw = atan2(-direction.x, -direction.z)
	var yaw_difference = wrapf(target_yaw - global_rotation.y, -PI, PI)
	var final_yaw = global_rotation.y + yaw_difference
	
	var takeoff_target = takeoff_position + floating_value
	var flight_target = mission_position + Vector3.UP * flight_height
	var flight_time = global_position.distance_to(flight_target) / flight_speed
	
	total_fly_time = flight_time + ((takeoff_landing_time - pilot_experience_modifier) * 2)
	
	var tween = create_tween()
	
	print("Pilot experience: " + str(pilot_experience))
	print("Pilot experience modifier: " + str(pilot_experience_modifier))
	print("FLY TIME IS " + str(5 - pilot_experience_modifier))
	
	#liftoff
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "global_position", takeoff_target, float((takeoff_landing_time - pilot_experience_modifier) / av_maneuverability))
	tween.parallel().tween_property(self, "global_rotation:y", final_yaw, float((takeoff_landing_time - pilot_experience_modifier) / av_maneuverability))
	
	tween.chain()
	#travel to misison
	tween.set_trans(Tween.TRANS_SINE)
	if av_stats["av_model"] == "AV-3":
		tween.set_ease(Tween.EASE_OUT)
	else:
		tween.set_ease(Tween.EASE_IN_OUT)

	tween.tween_property(self, "global_position", flight_target, flight_time / av_speed)

	tween.chain()
	#landing
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)

	tween.tween_property(self, "global_position", flight_target - floating_value - Vector3(0, flight_height, 0), float((takeoff_landing_time - pilot_experience_modifier) / av_maneuverability))
	await tween.finished
	
	var trip_cost = total_fly_time * av_stats["av_fuel_cost"]
	
	av_arrived.emit(total_fly_time, trip_cost)
	
func fly_back(hq_position, floating_value):
	var direction = hq_position - global_position
	direction.y = 0.0
	pilot_experience_modifier = float(pilot_experience) / 100
	
	if direction.length_squared() == 0.0:
		return
		
	var takeoff_position = global_position
	var target_yaw = atan2(-direction.x, -direction.z)
	var yaw_difference = wrapf(target_yaw - global_rotation.y, -PI, PI)
	var final_yaw = global_rotation.y + yaw_difference
	
	var takeoff_target = takeoff_position + floating_value
	var flight_target = hq_position + Vector3.UP * flight_height
	var flight_time = global_position.distance_to(flight_target) / flight_speed
	
	#total_fly_time = flight_time + ((takeoff_landing_time - pilot_experience_modifier) * 2)
	
	var tween = create_tween()
	
	print("Pilot experience: " + str(pilot_experience))
	print("Pilot experience modifier: " + str(pilot_experience_modifier))
	print("FLY TIME IS " + str(5 - pilot_experience_modifier))
	
	#liftoff
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "global_position", takeoff_target, float((takeoff_landing_time - pilot_experience_modifier) / av_maneuverability))
	tween.parallel().tween_property(self, "global_rotation:y", final_yaw, float((takeoff_landing_time - pilot_experience_modifier) / av_maneuverability))
	
	tween.chain()
	#travel to misison
	tween.set_trans(Tween.TRANS_SINE)
	if av_stats["av_model"] == "AV-3":
		tween.set_ease(Tween.EASE_OUT)
	else:
		tween.set_ease(Tween.EASE_IN_OUT)

	tween.tween_property(self, "global_position", flight_target, flight_time / av_speed)

	tween.chain()
	#landing
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)

	tween.tween_property(self, "global_position", flight_target - Vector3(0, flight_height, 0), float((takeoff_landing_time - pilot_experience_modifier) / av_maneuverability))
	await tween.finished
	
	av_returned.emit()
