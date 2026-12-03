extends Control

var operatives_list: Dictionary[int, Node]
var world_node
var list_id = 0

@onready var card_scene = preload("res://operative_card.tscn")

var operative

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	world_node = get_tree().current_scene
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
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
	
	operative = new_operative
	$Label.text = operative.operative_weapon.weapon_name
	
func change_operative():
	var current_operative = operatives_list[list_id]
	
	if operative == null:
		push_error("OPERATIVE NOT FOUND")
		return
	
	operative.operator_name = current_operative.operator_name
	operative.operative_class = current_operative.operative_class
	operative.main_operative_stat = current_operative.main_operative_stat
	operative.secondary_operative_stat = current_operative.secondary_operative_stat
	operative.experience = current_operative.experience
	operative.operative_weapon = current_operative.operative_weapon
	operative.update_labels()
	operative.change_bg_color()
	
	$Label.text = operative.operative_weapon.weapon_name
	
func update_operatives_list():
	operatives_list.clear()
	var place_id = 0
	for card_slot in $"../Hand/HBoxContainer".get_children():
		print("SLOT INFO: " + str(card_slot.operative_info))
		if card_slot.operative_info.is_empty() == true:
			print("OPERATIVE INFO DICTIONARY IS EMPTY")
			continue
		if card_slot.operative_info["node"] == null or card_slot.operative_info == null:
			print("SLOT INFO NOT FOUND " + str(card_slot.operative_info))
			continue
		operatives_list[place_id] = card_slot.operative_info["node"]
		print("ADDED " + str(operatives_list))
		place_id += 1

func _on_back_pressed() -> void:
	update_operatives_list()
	list_id -= 1
	if list_id < 0:
		list_id = operatives_list.size() - 1
	change_operative()


func _on_next_pressed() -> void:
	update_operatives_list()
	list_id += 1
	if list_id > operatives_list.size() - 1:
		list_id = 0
	change_operative()
