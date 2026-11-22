extends Panel

@export var slot_id: String

@export_enum("Operative", "Medic", "Pilot")
var accepted_class := "Operative"

var assigned_card: Control = null
var assigned_roster_card: Control = null
var assigned_data: Dictionary = {}

signal occupant_changed(slot_id, operative_data)


func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	return (
		data is Dictionary
		and data.has("operative_id")
		and data.has("card_node")
		and data.get("operative_class") == accepted_class
		and assigned_card == null
		and data.get("origin_slot") != self
	)


func clear_slot() -> void:
	if assigned_card == null:
		return

	assigned_card.queue_free()
	assigned_card = null
	assigned_data = {}

	occupant_changed.emit(slot_id, {})


func _drop_data(_at_position: Vector2, data: Variant) -> void:
	# Запоминаем слот, из которого тащат карточку.
	var old_slot = data.get("origin_slot")

	# Сначала создаём копию карточки.
	var source_card = data["card_node"] as Control
	
	assigned_card = source_card.duplicate() as Control

	# Сбрасываем положение, унаследованное от нижнего списка.
	assigned_card.position = Vector2.ZERO
	assigned_card.rotation = 0.0
	assigned_card.scale = Vector2.ONE
	assigned_card.custom_minimum_size = source_card.size

	# Копия должна знать, что теперь она находится в этом слоте.
	assigned_card.set("assigned_slot", self)

	# Не уменьшаем корень карточки: ниже уменьшим видимую панель внутри неё.
	assigned_card.set("base_scale", 1.0)

	# Если карточка пришла из другого слота, освобождаем тот слот.
	if old_slot != null and old_slot != self:
		old_slot.clear_slot()

	# Добавляем копию в центр слота.
	$CardHolder.add_child(assigned_card)

	# Сохраняем данные персонажа, убрав ссылки на узлы интерфейса.
	assigned_data = data.duplicate()
	assigned_data.erase("card_node")
	assigned_data.erase("origin_slot")
	assigned_roster_card = data["roster_card"]
	assigned_roster_card.set_assigned(true)
	assigned_card.set("roster_card", assigned_roster_card)

	occupant_changed.emit(slot_id, assigned_data)

	# Ждём, пока контейнер задаст карточке размер, затем уменьшаем её панель.
	await get_tree().process_frame

	var visual_card = assigned_card.get_node("OperativeCard") as Control
	visual_card.pivot_offset = visual_card.size / 2
	visual_card.scale = Vector2(0.6, 0.6)
