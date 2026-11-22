class_name OperativeSlotArea2
extends Area2D

@export_enum("active", "passive") var card_slot_status = "active"
var is_occupied = false
var occupied_card_id
var occupied_card_scene
var slot_id = 0
@export_enum("Assault", "Medic", "Pilot", "Any") var assigned_role_slot = "Any"
@export var slot_base_scale = 0.8

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func _set_card_duplicate(card_scene: PackedScene):
	occupied_card_scene = card_scene
	print(occupied_card_scene)
