extends Node

const CARD_NODE : PackedScene = preload("res://operative_card.tscn")
const SLOT_NODE : PackedScene = preload("res://card_slot.tscn")

var start_assault_operatives = 4
var start_medic_operatives = 2
var start_pilot_operatives = 1
var generated_cards_id_counter = 0

var keep_spawning_operatives = true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for i in start_assault_operatives:
		if start_assault_operatives > 0:
			add_card_slot("Assault")
			pass
	for i in start_medic_operatives:
		if start_medic_operatives > 0:
			add_card_slot("Medic")
			pass
	for i in start_pilot_operatives:
		if start_pilot_operatives > 0:
			add_card_slot("Pilot")
			pass
			
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func add_card_slot(operative_class_name) -> void:
	var card_slot_instance = SLOT_NODE.instantiate()
	var operative_card_instance = CARD_NODE.instantiate()
	
	operative_card_instance.operative_class = operative_class_name
	$"../Hand/HandSlots".add_child(card_slot_instance)
	operative_card_instance.is_random_generated = true
	$".".add_child(operative_card_instance)
	operative_card_instance.operative_id = generated_cards_id_counter
	generated_cards_id_counter += 1
	await get_tree().process_frame 
	operative_card_instance.global_position = card_slot_instance.global_position + card_slot_instance.size / 2
	operative_card_instance.origin_point = card_slot_instance.global_position + card_slot_instance.size / 2
	
