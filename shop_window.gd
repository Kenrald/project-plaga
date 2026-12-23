extends Control

@onready var operator_card: PackedScene = preload("res://operative_card.tscn")

@onready var card_slots: Array = [
	$CardSlots/card_slot1,
	$CardSlots/card_slot2,
	$CardSlots/card_slot3,
	$CardSlots/card_slot4,
	$CardSlots/card_slot5,
	$CardSlots/card_slot6
]
@onready var guaranteed_role_slots: Dictionary = {
	$CardSlots/card_slot1: "Assault",
	$CardSlots/card_slot2: "Medic",
	$CardSlots/card_slot3: "Pilot"
}

@onready var world = get_tree().current_scene

var available_slots: Array = []
var occupied_slots: Array = []
var cards_in_slots: Dictionary = {}


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	await spawn_cards()
	find_available_slots()
	$AV/AVImage/HaveCounter.text = str(world.avs_list["AV-1"])
	$AV/AVImage2/HaveCounter.text = str(world.avs_list["AV-2"])
	$AV/AVImage3/HaveCounter.text = str(world.avs_list["AV-3"])


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func spawn_cards():
	await get_tree().process_frame
	for child in $Cards.get_children():
		if child == null:
			return
		child.queue_free()
	for slot in card_slots:
		var card = operator_card.instantiate() as OperativeCard
		card.is_random_generated = true
		$Cards.add_child(card)
		if guaranteed_role_slots.has(slot):
			card.operative_class = guaranteed_role_slots[slot]
			card.update_labels()
			card.change_bg_color()
		await get_tree().process_frame
		card.assign_starter_slot(slot)
		
		var slot_center_canvas: Vector2 = (
			slot.get_global_transform() * (slot.size / 2.0)
		)

		var cards_transform: Transform2D = $Cards.get_global_transform()
		var slot_center_in_cards: Vector2 = (
			cards_transform.affine_inverse() * slot_center_canvas
		)
		
		card.snap_position = slot_center_in_cards
		card.origin_point = slot_center_in_cards
		card.absolute_origin_point = slot_center_in_cards
		card.is_totally_blocked = true
		
		slot.get_node("BuyButton").text = "BUY (" + str(card.cost) + ")"
		slot.get_node("BuyButton").disabled = false

		
		cards_in_slots[slot] = card
		occupied_slots.append(slot)
		

func find_available_slots():
	for slot in card_slots:
		if occupied_slots.has(slot) == false:
			available_slots.append(slot)

func buy_button(card_node, button):
	if card_node == null:
		push_error("Card not found in slot")
		return
	
	var card = card_node
	var cards_node = $"../Cards"
	var card_cost = card.cost
	var world_node = $"../../../.."
	
	if world_node.money < card.cost:
		return
	
	var first_available_slot_in_hand = $"../Hand".find_first_available_slot()
	
	card.is_totally_blocked = false
	card.is_totally_blocked = false
	card.is_blocked = false
	card.is_draggable = false
	card.is_in_cursor = false
	card.can_be_dragged = true
	card.can_focus = true
	card.reparent(cards_node, true)
	card.assign_starter_slot(first_available_slot_in_hand)
	if world_node == null:
		push_error("World node not found")
		return
	world_node.money -= card_cost
	world_node.update_money()
	button.disabled = true

func _on_buy_button_pressed() -> void:
	buy_button(cards_in_slots[$CardSlots/card_slot1], $CardSlots/card_slot1/BuyButton)


func _on_buy_button_pressed2() -> void:
	buy_button(cards_in_slots[$CardSlots/card_slot2], $CardSlots/card_slot2/BuyButton)


func _on_buy_button_pressed3() -> void:
	buy_button(cards_in_slots[$CardSlots/card_slot3], $CardSlots/card_slot3/BuyButton)


func _on_buy_button_pressed4() -> void:
	buy_button(cards_in_slots[$CardSlots/card_slot4], $CardSlots/card_slot4/BuyButton)


func _on_buy_button_pressed5() -> void:
	buy_button(cards_in_slots[$CardSlots/card_slot5], $CardSlots/card_slot5/BuyButton)


func _on_buy_button_pressed6() -> void:
	buy_button(cards_in_slots[$CardSlots/card_slot6], $CardSlots/card_slot6/BuyButton)
	

func update_avs_labels():
	$AV/AVImage/HaveCounter.text = str(world.avs_list["AV-1"])
	$AV/AVImage2/HaveCounter.text = str(world.avs_list["AV-2"])
	$AV/AVImage3/HaveCounter.text = str(world.avs_list["AV-3"])
	
func _on_av1_buy_button_pressed() -> void:
	if world.money >= 1000:
		world.money -= 1000
		world.update_money()
		world.avs_list["AV-1"] += 1
		update_avs_labels()


func _on_av1_sell_button_pressed() -> void:
	if world.avs_list["AV-1"] <= 0:
		return
	var av_count = 0
	for av in world.avs_list.values():
		av_count += av
	if av_count >= 2:
		world.money += 700
		world.update_money()
		world.avs_list["AV-1"] -= 1
		update_avs_labels()


func _on_av2_buy_button_pressed() -> void:
	if world.money >= 2500:
		world.money -= 2500
		world.update_money()
		world.avs_list["AV-2"] += 1
		update_avs_labels()


func _on_av2_sell_button_pressed() -> void:
	if world.avs_list["AV-2"] <= 0:
		return
	var av_count = 0
	for av in world.avs_list.values():
		av_count += av
	if av_count >= 2:
		world.money += 1500
		world.update_money()
		world.avs_list["AV-2"] -= 1
		update_avs_labels()


func _on_av3_buy_button_pressed() -> void:
	if world.money >= 5000:
		world.money -= 5000
		world.update_money()
		world.avs_list["AV-3"] += 1
		update_avs_labels()


func _on_av3_sell_button_pressed() -> void:
	if world.avs_list["AV-3"] <= 0:
		return
	var av_count = 0
	for av in world.avs_list.values():
		av_count += av
	print(av_count)
	if av_count >= 2:
		world.money += 3500
		world.update_money()
		world.avs_list["AV-3"] -= 1
		update_avs_labels()
