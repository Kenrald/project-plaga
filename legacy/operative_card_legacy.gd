extends Control

var assigned_slot: Control = null
@export_enum("Operative", "Medic", "Pilot") var operative_class: String = "Operative"
#possible classes - operative, medic, pilot

@export var base_scale := 1.0

@export var operative_id = 1

#operative skills
@export var attack = 0
@export var defence = 0
#medic skills
@export var combat = 0
@export var first_aid = 0
#pilot skills
@export var pilot = 0
@export var gunner = 0

var roster_card: Control = null
var is_assigned := false


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$OperativeCard/MarginContainer/VBoxContainer/Role.text = operative_class
	if operative_class == "Operative":
		$OperativeCard/MarginContainer/VBoxContainer/Stats.text = "Attack - " + str(attack) + "\nDefence - " + str(defence)
	elif operative_class == "Medic":
		$OperativeCard/MarginContainer/VBoxContainer/Stats.text = "First Aid - " + str(first_aid) + "\nCombat support - " + str(combat)
	elif operative_class == "Pilot":
		$OperativeCard/MarginContainer/VBoxContainer/Stats.text = "Piloting - " + str(pilot) + "\nGunner - " + str(gunner)
	await get_tree().process_frame
	pivot_offset = size / 2
	scale = Vector2.ONE * base_scale
	if roster_card == null:
		roster_card = self

	update_availability_look()
func set_assigned(value: bool) -> void:
	is_assigned = value
	update_availability_look()


func update_availability_look() -> void:
	if is_assigned:
		modulate = Color(0.5, 0.5, 0.5, 1.0)
	else:
		modulate = Color.WHITE

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _get_drag_data(_at_position: Vector2) -> Variant:
	if self == roster_card and is_assigned:
		return null
	var drag_data = {
		"operative_id": operative_id,
		"operative_class": operative_class,
		"attack": attack,
		"defence": defence,
		"combat": combat,
		"first_aid": first_aid,
		"pilot": pilot,
		"gunner": gunner,
		"card_node": self,
		"origin_slot": assigned_slot,
		"roster_card": roster_card
		}	
	
	var preview_wrapper := Control.new()
	preview_wrapper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	preview_wrapper.size = size * 0.6 * base_scale
	preview_wrapper.custom_minimum_size = preview_wrapper.size

	var card_preview := duplicate() as Control
	card_preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card_preview.pivot_offset = Vector2.ZERO
	card_preview.scale = Vector2(0.6 * base_scale, 0.6 * base_scale)

	# Курсор останется над тем местом карточки, где её схватили.
	card_preview.position = -_at_position * 0.6 * base_scale

	preview_wrapper.add_child(card_preview)
	set_drag_preview(preview_wrapper)

	return drag_data

func _on_mouse_entered() -> void:
	$".".scale = Vector2(1.1 * base_scale, 1.1 * base_scale)
	z_index = 1



func _on_mouse_exited() -> void:
	$".".scale = Vector2.ONE * base_scale
	z_index = 0
