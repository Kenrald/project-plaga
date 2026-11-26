extends Node

var call_window : PackedScene = preload("res://call_window.tscn")
var call_marker : PackedScene = preload("res://call_marker.tscn")
var av_model : PackedScene = preload("res://mission_av_model.tscn")

var spawn_call_min_time = 20
var spawn_call_max_time = 40
var marker_lifetime = 30

@export var float_above_target = 0.3
@export var call_pool: Array[CallDefinition] = []
var available_calls: Array[CallDefinition] = []

var floating_value = Vector3(0, float_above_target, 0)
var chosen_call: CallDefinition

@onready var spawn_timer = $CallSpawnTimer
@onready var marker_collection = $"../mission_marker_collection"

var active_calls : Array[Node3D] = []

var spawn_points : Array[Marker3D] = []
var occupied_spawn_points : Array[Marker3D] = []
var available_spawn_points : Array[Marker3D] = []

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	spawn_timer.timeout.connect(on_spawn_timeout)
	get_spawn_points()
	spawn_timer_func()
	spawn_call_marker()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func choose_call() -> CallDefinition:
	if available_calls.is_empty():
		available_calls = call_pool.duplicate()
	if available_calls.is_empty():
		push_error("Call Handler does not have a call")
		return null
	
	var index := randi_range(0, available_calls.size() - 1)
	return available_calls.pop_at(index)


func _on_call_marker_selected(description: String, patient_status: String, image: Texture2D, marker: Node3D) -> void:
	var call_window_instance = call_window.instantiate()
	call_window_instance.close_requested.connect(on_call_window_close_requested.bind(call_window_instance))
	call_window_instance.send_squad_requested.connect(on_send_squad_requested.bind(marker, call_window_instance))
	call_window_instance.mission_debrief_text = chosen_call.description
	call_window_instance.patient_status_text = chosen_call.patient_status
	call_window_instance.call_sprite = chosen_call.image
	call_window_instance.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	add_child(call_window_instance)
	get_tree().paused = true
	PhysicsServer2D.set_active(true)

func on_send_squad_requested(team_data: Dictionary, seats_data: Dictionary, av_data: Dictionary, marker: Node3D, window: Control):
	
	marker.dispatch_team(team_data, seats_data, av_data)
	
	#sends all cards in the call window back in hand and marks them as blocked
	for node in get_tree().get_nodes_in_group("operatives_selected_for_mission"):
		var card = node as OperativeCard
		
		if card == null:
			continue
		card.is_blocked = true
		card.card_block()
		if card.previous_candidate_slot != null \
		and window.is_ancestor_of(card.previous_candidate_slot):
			card.return_to_hand()
	#spawns av model
	window.queue_free()
	get_tree().paused = false


func on_call_window_close_requested(window: Control):
	for node in get_tree().get_nodes_in_group("operative_cards"):
		var card := node as OperativeCard
		
		if card == null:
			return
		if card.previous_candidate_slot != null \
		and window.is_ancestor_of(card.previous_candidate_slot):
			card.return_to_hand()

func spawn_call_marker():
	check_for_available_points()
	if available_spawn_points.is_empty():
		return
	var spawn_point = available_spawn_points.pick_random()
	occupied_spawn_points.append(spawn_point)
	chosen_call = choose_call()
	var call_marker_instance = call_marker.instantiate()
	call_marker_instance.lifetime_seconds = marker_lifetime
	call_marker_instance.selected.connect(_on_call_marker_selected)
	call_marker_instance.expired.connect(on_expired_timer)
	call_marker_instance.assigned_marker = spawn_point
	call_marker_instance.av_floating_value = floating_value
	call_marker_instance.call_definition = chosen_call
	add_child(call_marker_instance)
	call_marker_instance.global_position = spawn_point.global_position + floating_value
	print(str(call_marker_instance.global_position) + ", " + str(spawn_point.global_position))
	active_calls.append(call_marker_instance)
	print(active_calls)


func get_spawn_points():
	for child in marker_collection.get_children():
		if child is Marker3D:
			spawn_points.append(child)

func on_spawn_timeout():
	check_for_available_points()
	spawn_call_marker()
	spawn_timer_func()

func spawn_timer_func():
	spawn_timer.one_shot = true
	spawn_timer.wait_time = randi_range(spawn_call_min_time, spawn_call_max_time)
	spawn_timer.start()

func check_for_available_points():
	available_spawn_points.clear()
	for point in spawn_points:
		if not occupied_spawn_points.has(point):
			available_spawn_points.append(point)

			
func on_expired_timer(spawn_point, active_call_marker):
	occupied_spawn_points.erase(spawn_point)
	active_calls.erase(active_call_marker)
	print(active_calls)
