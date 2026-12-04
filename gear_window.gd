extends Control

var operatives_list: Dictionary[int, Node]
var world_node
var list_id = 0

const ASSAULT_RIFLE: WeaponDefiniton = preload("res://Items/Weapons/assault_rifle.tres")
const SHOTGUN: WeaponDefiniton = preload("res://Items/Weapons/shotgun.tres")
const PISTOL: WeaponDefiniton = preload("res://Items/Weapons/pistol.tres")

@onready var card_scene = preload("res://operative_card.tscn")

var operative

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_WHEN_PAUSED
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
	new_operative.operative_weapon = current_operative.operative_weapon
	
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
	new_operative.card_block()
	
	if new_operative.operative_class == "Medic" or new_operative.operative_class == "Pilot":
		$WeaponButton.disabled = true
		$WeaponButton/WrongClass.visible = true
	else:
		$WeaponButton.disabled = false
		$WeaponButton/WrongClass.visible = false
	
	operative = new_operative
	update_weapon_display(operative.operative_weapon)
	
func update_weapon_display(weapon: WeaponDefiniton):
	$WeaponButton.text = weapon.weapon_name
	$WeaponButton/WeaponDropDown.hide()
	$WeaponButton/WeaponStats/Damage.text = "Damage - " + str(weapon.weapon_damage)
	$WeaponButton/WeaponStats/AttackSpeed.text = "Attack speed - " + str(weapon.weapon_cooldown)
	$WeaponButton/WeaponStats/CostPerRound.text = "Cost per round - $" + str(weapon.cost_per_round)
	
func change_operative():
	if operatives_list.is_empty():
		return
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
	
	$WeaponButton.text = operative.operative_weapon.weapon_name
	
	if operative.operative_class == "Medic" or operative.operative_class == "Pilot":
		$WeaponButton.disabled = true
		$WeaponButton/WrongClass.visible = true
	else:
		$WeaponButton.disabled = false
		$WeaponButton/WrongClass.visible = false
	
func update_operatives_list():
	operatives_list.clear()
	var place_id = 0
	
	for child in $"../Hand/HBoxContainer".get_children():
		var hand_slot = child as OperativeSlotArea
		if hand_slot == null:
			continue
		
		var raw_card: Variant = hand_slot.operative_info.get("node")
		
		if raw_card == null:
			continue
		
		if not is_instance_valid(raw_card):
			hand_slot.operative_info.clear()
			hand_slot.is_occupied = false
			hand_slot.occupied_card_id = null
			hand_slot.main_stat = 0
			hand_slot.secondary_stat = 0
			continue
		
		var card = raw_card as OperativeCard
		if card == null:
			continue
		
		operatives_list[place_id] = card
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


func _on_weapon_button_pressed() -> void:
	$WeaponButton/WeaponDropDown.visible = !$WeaponButton/WeaponDropDown.visible


func _on_weapon_button_mouse_exited() -> void:
	pass


func _on_pistol_button_pressed() -> void:
	$WeaponButton.text = str("Pistol")
	operatives_list[list_id].operative_weapon = PISTOL
	$WeaponButton/WeaponDropDown.visible = false
	
	$WeaponButton/WeaponStats/Damage.text = "Damage - " + str(PISTOL.weapon_damage)
	$WeaponButton/WeaponStats/AttackSpeed.text = "Attack speed - " + str(PISTOL.weapon_cooldown)
	$WeaponButton/WeaponStats/CostPerRound.text = "Cost per round - $" + str(PISTOL.cost_per_round)


func _on_shotgun_button_pressed() -> void:
	$WeaponButton.text = str("Shotgun")
	operatives_list[list_id].operative_weapon = SHOTGUN
	$WeaponButton/WeaponDropDown.visible = false
	
	$WeaponButton/WeaponStats/Damage.text = "Damage - " + str(SHOTGUN.weapon_damage)
	$WeaponButton/WeaponStats/AttackSpeed.text = "Attack speed - " + str(SHOTGUN.weapon_cooldown)
	$WeaponButton/WeaponStats/CostPerRound.text = "Cost per round - $" + str(SHOTGUN.cost_per_round)


func _on_ar_button_pressed() -> void:
	$WeaponButton.text = str("Assault Rifle")
	operatives_list[list_id].operative_weapon = ASSAULT_RIFLE
	$WeaponButton/WeaponDropDown.visible = false
	
	$WeaponButton/WeaponStats/Damage.text = "Damage - " + str(ASSAULT_RIFLE.weapon_damage)
	$WeaponButton/WeaponStats/AttackSpeed.text = "Attack speed - " + str(ASSAULT_RIFLE.weapon_cooldown)
	$WeaponButton/WeaponStats/CostPerRound.text = "Cost per round - $" + str(ASSAULT_RIFLE.cost_per_round)

func _on_button_pressed() -> void:
	queue_free()


func _on_light_armor_button_pressed() -> void:
	$ArmorButton.text = str("Light Armor")
	#operatives_list[list_id].operative_armor = LIGHT_ARMOR
	$ArmorButton/ArmorDropDown.visible = false


func _on_medium_armor_button_pressed() -> void:
	$ArmorButton.text = str("Medium Armor")
	#operatives_list[list_id].operative_armor = MEDIUM_ARMOR
	$ArmorButton/ArmorDropDown.visible = false


func _on_heavy_armor_button_pressed() -> void:
	$ArmorButton.text = str("Heavy Armor")
	#operatives_list[list_id].operative_armor = HEAVY_ARMOR
	$ArmorButton/ArmorDropDown.visible = false


func _on_fire_pressed() -> void:
	$card_slot/Fire/BGBlock.visible = true


func _on_back_button_pressed() -> void:
	$card_slot/Fire/BGBlock.visible = false


func _on_fire_button_pressed() -> void:
	$card_slot/Fire/BGBlock.visible = false
	
	var raw_fired_operative = operatives_list.get(list_id)
	
	if not is_instance_valid(raw_fired_operative):
		update_operatives_list()
		
		if operative != null and is_instance_valid(operative):
			operative.queue_free()
		operative == null
		
		if operatives_list.is_empty():
			return
	
		list_id = 0
		spawn_example_card()
		return
	
	
	var fired_operative := raw_fired_operative as OperativeCard
	if fired_operative == null:
		return
	
	var hand_slot := fired_operative.previous_candidate_slot
	if is_instance_valid(hand_slot):
		hand_slot.is_occupied = false
		hand_slot.occupied_card_id = null
		hand_slot.operative_info.clear()
	
	fired_operative.queue_free()
	
	if operative != null and is_instance_valid(operative):
		operative.queue_free()
	operative = null
	
	await get_tree().process_frame
	update_operatives_list()
	
	if operatives_list.is_empty():
		list_id = 0
		return
	
	list_id = 0
	spawn_example_card()
	
	#operatives_list[list_id].queue_free()
	#operative.queue_free()
	#operatives_list.clear()
	#await get_tree().process_frame
	#update_operatives_list()
	#spawn_example_card()
