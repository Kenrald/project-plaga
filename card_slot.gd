class_name OperativeSlotArea
extends Control

#whether the slot can be dragget onto or is static
@export_enum("active", "static", "mission", "inactive") var card_slot_status = "active"
@export_enum("Assault", "Medic", "Pilot", "Any") var assigned_role_slot = "Any"
@export_enum("PilotSeat", "AssaultSeat1", "AssaultSeat2", "AssaultSeat3", "AssaultSeat4", "MedicSeat", "AssistantSeat", "NONE") var seat_type = "NONE"

var operative_info: Dictionary = {
	"name": null,
	"role": null,
	"health": null,
	"main_skill": null,
	"secondary_skill": null,
	"weapon": null,
	"node": null
}

var is_occupied = false
var occupied_card_id
var occupied_card_scene
var slot_id = 0
@export var can_card_change_scale = true

var main_stat = 0
var secondary_stat = 0
var current_card_role = "Null"

signal update_stats

@export var slot_base_scale = 1.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
