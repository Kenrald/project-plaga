extends Node

var operative_card_scene : PackedScene = preload("res://operative_card.tscn")
var current_operative_id = 7
var selected_slot_id = 0
var avs_list: Dictionary[String, int] = {
	"AV-1": 1,
	"AV-2": 0,
	"AV-3": 1
}

var days = 1
var time = 0
var display_time: String
var hours: int
var minutes: int
var time_since_last_tick = 0.0
@export var day_duration_in_minutes: int = 5
var tick_time

@export var money: int = 1000

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	tick_time = 1 / (1440 / (float(day_duration_in_minutes) * 60))
	update_money()
	await get_tree().process_frame
	spawn_cards_in_slots()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	time_since_last_tick += delta
	if time_since_last_tick > tick_time:
		time += 1
		time_since_last_tick -= tick_time
	
	minutes = time - (hours * 60)
	if minutes > 59:
		hours += 1
	
	if hours < 10 and minutes < 10:
		$"UI Scene/CanvasLayer/Time".text = "0" + str(hours) + ":" + "0" + str(minutes)
	elif hours < 10 and minutes >= 10:
		$"UI Scene/CanvasLayer/Time".text = "0" + str(hours) + ":" + str(minutes)
	elif hours >= 10 and minutes >= 10:
		$"UI Scene/CanvasLayer/Time".text = str(hours) + ":" + str(minutes)
	elif hours >= 10 and minutes < 10:
		$"UI Scene/CanvasLayer/Time".text = str(hours) + ":" + "0" + str(minutes)
	else:
		$"UI Scene/CanvasLayer/Time".text = str(hours) + ":" + str(minutes)
	
	if time > 1439:
		time = 0
		hours = 0
		minutes = 0
		days += 1
		$"UI Scene/CanvasLayer/Days".text = "Day " + str(days)

func update_money():
	$"UI Scene/CanvasLayer/MainUI/MoneyCounter".text = "$" + str(money)

func spawn_cards_in_slots():
	for child in $"UI Scene/CanvasLayer/MainUI/Cards".get_children():
		if child is OperativeCard:
			child.assign_starter_slot($"UI Scene/CanvasLayer/MainUI/Hand/HBoxContainer".get_child(selected_slot_id))
			$"UI Scene/CanvasLayer/MainUI/Hand/HBoxContainer".get_child(selected_slot_id).operative_info = {
			"name": child.operator_name,
			"role": child.operative_class,
			"health": child.health,
			"main_skill": child.main_operative_stat,
			"secondary_skill": child.secondary_operative_stat,
			"weapon": child.operative_weapon,
			"node": child
			}
			selected_slot_id += 1


func _on_store_button_pressed() -> void:
	get_tree().paused = true
	var tween = get_tree().create_tween()
	$"UI Scene/CanvasLayer/MainUI/ShopWindow".update_avs_labels()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property($"UI Scene/CanvasLayer/MainUI/ShopWindow", "global_position", Vector2(70, 0), 0.4).set_trans(Tween.TRANS_EXPO)
	tween.chain()
	tween.tween_property($"UI Scene/CanvasLayer/MainUI/ShopWindow", "global_position", Vector2(0, 0), 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


func _on_store_close_button_pressed() -> void:
	get_tree().paused = false
	var tween = get_tree().create_tween()
	tween.tween_property($"UI Scene/CanvasLayer/MainUI/ShopWindow", "global_position", Vector2(-$"UI Scene/CanvasLayer/MainUI/ShopWindow".size.x, 0), 0.4).set_trans(Tween.TRANS_EXPO)

func _on_gear_button_pressed() -> void:
	get_tree().paused = true
	var tween = get_tree().create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property($"UI Scene/CanvasLayer/MainUI/GearWindow", "global_position", Vector2(70, 0), 0.4).set_trans(Tween.TRANS_EXPO)
	tween.chain()
	tween.tween_property($"UI Scene/CanvasLayer/MainUI/GearWindow", "global_position", Vector2(0, 0), 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


func _on_gear_close_button_pressed() -> void:
	get_tree().paused = false
	var tween = get_tree().create_tween()
	tween.tween_property($"UI Scene/CanvasLayer/MainUI/GearWindow", "global_position", Vector2(-$"UI Scene/CanvasLayer/MainUI/GearWindow".size.x, 0), 0.4).set_trans(Tween.TRANS_EXPO)
