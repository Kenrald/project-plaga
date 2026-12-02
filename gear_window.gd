extends Control

var operatives_list: Dictionary[int, Node]
var world_node

@onready var card_scene = preload("res://operative_card.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	world_node = get_tree().current_scene
	update_operatives_list()
	spawn_example_card()
	
	

func spawn_example_card():
	if operatives_list.is_empty():
		return
	var new_operative = card_scene.instantiate()
	var current_operative_id = operatives_list.keys()[0]
	var current_operative = operatives_list[current_operative_id]
	
	new_operative.operator_name = current_operative.operator_name
	new_operative.operative_class = current_operative.operative_class
	new_operative.main_operative_stat = current_operative.main_operative_stat
	new_operative.secondary_operative_stat = current_operative.secondary_operative_stat
	new_operative.experience = current_operative.experience
	
	new_operative.update_labels()
	
	$card_slot.add_child(new_operative)
	new_operative.update_labels()
	await get_tree().process_frame
	
	new_operative.assign_starter_slot($card_slot)
	new_operative.is_totally_blocked = true
	
	var slot_center = $card_slot.size / 2.0
	new_operative.snap_position = slot_center
	new_operative.origin_point = slot_center
	new_operative.absolute_origin_point = slot_center
	

	
	
func update_operatives_list():
	operatives_list.clear()
	var place_id = 0
	for operative in %Cards.get_children():
		operatives_list[place_id] = operative
		place_id += 1
