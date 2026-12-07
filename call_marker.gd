extends Node3D

signal selected(description: String, patient_status: String, image: Texture2D, marker: Node3D)

@export_multiline var description := ""
@export_multiline var patient_status := ""
@export var image: Texture2D
var assigned_marker : Marker3D

@onready var text_label = $VisualAnchor/IconViewport/MarkerUI/Label
@onready var world = get_tree().current_scene

var quest_window = preload("res://mission_quest_window.tscn")
var battle_window = preload("res://BattleSimulation/battle_session.tscn")
var av_model : PackedScene = preload("res://mission_av_model.tscn")
var av_model_child
var av_stats

var call_definition: CallDefinition

@export_enum("Quest", "Stat check") var call_type = "Quest"
var required_attack = 0
var required_defence = 0
var required_first_aid = 0
var required_piloting = 0

var default_xp_gain = 50

var dispatched_team: Dictionary = {}
var dispatched_team_info: Dictionary

var is_dispatched = false

signal expired

var av_floating_value

var is_countdown_text = true

var distance_to_mission

@export var lifetime_seconds = 30.0
@onready var lifetime_timer: Timer = $Timer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	call_type = call_definition.call_type
	lifetime_timer.one_shot = true
	lifetime_timer.timeout.connect(_on_lifetime_out)
	lifetime_timer.start(lifetime_seconds)
	
	required_attack = 0
	required_defence = 0
	
	for requirement in call_definition.stat_requirements:
		if requirement.stat_key == "assault_attack_stat":
			required_attack = requirement.minimum_value
		elif requirement.stat_key == "assault_defence_stat":
			required_defence = requirement.minimum_value
		elif requirement.stat_key == "medic_first_aid_stat":
			required_first_aid = requirement.minimum_value
		elif requirement.stat_key == "pilot_piloting_stat":
			required_piloting = requirement.minimum_value
			

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if is_countdown_text == true:
		text_label.text = "0:" + str(int(lifetime_timer.time_left))

func _on_area_3d_input_event(_camera: Node, event: InputEvent, _event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	var image = preload("res://icon.svg")
	if event is InputEventMouseButton \
	and event.button_index == MOUSE_BUTTON_LEFT \
	and event.pressed:
		selected.emit(call_definition.description, call_definition.patient_status, call_definition.image, self)

func dispatch_team(team_data: Dictionary, seats_data, av_data):
	var hq_coordinates = $"../../other_marker_collection/HQ_Marker".global_position
	var mission_coordinates = global_position
	var av_model_instance = av_model.instantiate()
	av_stats = av_data
	
	$Timer.paused = true
	dispatched_team = team_data
	print("Получена информация оперативников: " + str(seats_data))
	dispatched_team_info = seats_data
	is_dispatched = true
	$VisualAnchor/Area3D.input_ray_pickable = false
	is_countdown_text = false
	text_label.text = "TEAM EN ROUTE"
	distance_to_mission = hq_coordinates.distance_to(mission_coordinates)
	print(str(distance_to_mission))
	#spawns AV and handles its logic
	var pilot_info: Dictionary = seats_data.get(&"pilot_seat", {})
	var pilot_skill = pilot_info.get("main_skill")
	if pilot_skill == null:
		push_error("Pilot skill not found when spawning AV")
		av_model_instance.pilot_experience = 0
	else:
		av_model_instance.pilot_experience = pilot_skill
	
	av_model_instance.av_stats = av_data
	av_model_instance.mission_coordinates = global_position
	av_model_instance.av_arrived.connect(on_av_arrived)
	av_model_instance.av_returned.connect(on_av_returned)
	add_child(av_model_instance)
	av_model_child = av_model_instance
	av_model_instance.global_position = $"../../other_marker_collection/HQ_Marker".global_position
	av_model_instance.fly_to(global_position, av_floating_value)
	
	
func on_av_arrived(fly_time, trip_cost):
	match call_definition.call_type:
		CallDefinition.CallType.QUEST:
			var quest_window_instance = quest_window.instantiate()
			quest_window_instance.quest_finished.connect(on_finished_quest)
			quest_window_instance.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
			quest_window_instance.seats_info = dispatched_team_info
			quest_window_instance.patient_status -= fly_time + ($Timer.wait_time - $Timer.time_left)
			quest_window_instance.quest_definition = call_definition.quest_definition
			quest_window_instance.mission_expenses["Fuel"] = quest_window_instance.mission_expenses.get("Fuel", 0) + trip_cost
			add_child(quest_window_instance)
			get_tree().paused = true
		CallDefinition.CallType.STAT_CHECK:
			resolve_stat_call(fly_time)
		CallDefinition.CallType.AUTOBATTLER:
			var battle_window_instance = battle_window.instantiate()
			battle_window_instance.battle_finished.connect(on_finished_quest)
			battle_window_instance.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
			battle_window_instance.team_data = dispatched_team
			battle_window_instance.battle_definition = call_definition.battle_definition
			battle_window_instance.get_child(0).mission_expenses["Fuel"] = battle_window_instance.get_child(0).mission_expenses.get("Fuel", 0) + trip_cost
			for operative in dispatched_team_info:
				battle_window_instance.operative_list.append(dispatched_team_info[operative])
			add_child(battle_window_instance)
			get_tree().paused = true


func resolve_stat_call(fly_time):
	#var team_attack = dispatched_team.get("assault_attack_stat", 0)
	#var team_defence = dispatched_team.get("assault_defence_stat", 0)
	#
	#var attack_passed = team_attack >= required_attack
	#var defence_passed = team_defence >= required_defence
	
	var success := check_stat_requirement()
	
	var quest_window_instance = quest_window.instantiate()
	quest_window_instance.quest_finished.connect(on_finished_quest)
	quest_window_instance.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	quest_window_instance.seats_info = dispatched_team_info
	quest_window_instance.patient_status -= fly_time + ($Timer.wait_time - $Timer.time_left)
	get_tree().paused = true
	if success == true:
		quest_window_instance.end_text_local = call_definition.stat_success_end_text
	else:
		quest_window_instance.end_text_local = call_definition.stat_failure_end_text
	
	assign_stat_check_results(quest_window_instance)
	
	add_child(quest_window_instance)
	quest_window_instance.quest_end(true)

func check_stat_requirement() -> bool:
	for requirement: StatCheck in call_definition.stat_requirements:
		var actual_value: int = int(
			dispatched_team.get(requirement.stat_key, 0)
		)
		if actual_value < requirement.minimum_value:
			return false
	return true

func assign_stat_check_results(instance):
	instance.mission_experience["pilot_xp"] = default_xp_gain
	instance.mission_experience["assault_xp"] = default_xp_gain
	instance.mission_experience["medic_xp"] = default_xp_gain
	


func on_av_returned():
	for seat_key in dispatched_team_info.keys():
		var seat_info: Dictionary = dispatched_team_info[seat_key]
		var card = seat_info.get("node")
		if not is_instance_valid(card):
			continue

		card.remove_from_group("operatives_selected_for_mission")
		card.card_block()
		print("Оперативник разблокирован: ", seat_key)
		var av_model_name = av_stats["av_model"]
		world.avs_list[av_model_name] += 1
	queue_free()

func on_finished_quest():
	var hq_coordinates = $"../../other_marker_collection/HQ_Marker".global_position
	$VisualAnchor.visible = false
	av_model_child.fly_back(hq_coordinates, av_floating_value)
	world.finished_calls += 1

func _on_lifetime_out():
	var world = get_tree().current_scene
	expired.emit(assigned_marker, self)
	world.money -= 300
	world.expenses["Missed calls"] = get_tree().current_scene.expenses.get("Missed calls", 0) + 300
	world.update_money()
	world.subscriptions -= 1
	world.update_subscriptions()
	world.missed_calls += 1
	queue_free()
