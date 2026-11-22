extends Control

@export var max_slots = 20
@export var current_slots = 20
var slot_scene : PackedScene = preload("res://hand_card_slot.tscn")
var current_slot_id = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print(slot_scene)
	onready_spawn_slots()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func onready_spawn_slots():
	for i in current_slots:
		var slot = slot_scene.instantiate()
		slot.slot_id = current_slot_id
		slot.slot_base_scale = 0.33
		$HBoxContainer.add_child(slot)
		current_slot_id += 1

func spawn_new_slot():
	pass
