extends Node

var operative_card_scene : PackedScene = preload("res://operative_card.tscn")
var current_operative_id = 7
var selected_slot_id = 0

@export var money: int = 1000

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	update_money()
	await get_tree().process_frame
	spawn_cards_in_slots()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func update_money():
	$"UI Scene/CanvasLayer/MainUI/MoneyCounter".text = "$" + str(money)

func spawn_cards_in_slots():
	for child in $"UI Scene/CanvasLayer/MainUI/Cards".get_children():
		if child is OperativeCard:
			child.assign_starter_slot($"UI Scene/CanvasLayer/MainUI/Hand/HBoxContainer".get_child(selected_slot_id))
			
			selected_slot_id += 1
