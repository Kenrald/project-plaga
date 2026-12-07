class_name OperativeCard
extends Control

const ASSAULT_RIFLE: WeaponDefiniton = preload("res://Items/Weapons/assault_rifle.tres")
const SHOTGUN: WeaponDefiniton = preload("res://Items/Weapons/shotgun.tres")
const PISTOL: WeaponDefiniton = preload("res://Items/Weapons/pistol.tres")

@export_enum("Assault", "Medic", "Pilot") var operative_class := "Assault"
@export var operative_weapon: WeaponDefiniton = PISTOL
@export var operative_id := 1
@export var max_health: int = 100
@export var health: int = 100
var regen_rate = 25


var is_draggable = false
var is_in_cursor = false
var is_above_slot = false
var can_focus = true
var delay = 10
var mouse_offset = Vector2.ZERO

var panel_style = StyleBoxFlat.new()

@export var is_random_generated = false
@export var random_generation_modifier = 0
@export var name_is_random = false

@export var base_scale = 1.0
var target_scale : Vector2 = Vector2(1.0, 1.0)

var can_be_dragged = true
var is_blocked = false
var is_dead = false
var is_totally_blocked = false
@export var experience: int = 0


var origin_point
var absolute_origin_point
var absolute_origin_point_scale : Vector2
var snap_position
var can_change_scale = true

var candidate_slot : OperativeSlotArea = null
var previous_candidate_slot : OperativeSlotArea = null
const FIRST_NAMES: Array[String] = [
	"Alex", "Maya", "Mateo", "Sofia", "Jordan",
	"Camila", "Diego", "Ava", "Kai", "Elena",
	"Marcus", "Isabella", "Javier", "Grace", "Adrian",
	"Valentina", "Noah", "Mia", "Luis", "Chloe",
	"Daniel", "Gabriela", "Ethan", "Lucia", "Andre",
	"Naomi", "Carlos", "Zoe", "Julian", "Amara",
	"Angel", "Emily", "Rafael", "Luna", "Isaiah",
	"Olivia", "Nico", "Daniela", "Elijah", "Leilani",
	"Gabriel", "Natalie", "Victor", "Aria", "Samuel",
	"Yuna", "Miguel", "Layla", "Darius", "Evelyn",
	"Kevin", "Ximena", "Malcolm", "Jasmine", "Henry",
	"Marisol", "Anthony", "Hana", "Omar", "Bella",
	"Vincent", "Priya", "David", "Selena", "Emilio",
	"Sarah", "Justin", "Fatima", "Patrick", "Reina",
	"Jonathan", "Aaliyah", "Robert", "Rosa", "George",
	"Mina", "Xavier", "Taylor", "Antonio", "Nia",
	"Steven", "Yuki", "Thomas", "Karina", "Wesley",
	"Anika", "Christopher", "Carmen", "Eric", "Mei",
	"Mario", "Gabrielle", "Harold", "Anahi", "Benny",
	"Joon", "Derek", "Mariah", "Francisco", "Sasha"
]

var operator_name: String

var cost: int = 0

var hand_scale: Vector2

@export var main_operative_stat = 0
@export var secondary_operative_stat = 0

# Called when the node enters the scene tree for the first time.

func _ready() -> void:
	if is_random_generated == true:
		random_generation(random_generation_modifier)
	add_to_group("operative_cards")
	update_experience(0)
	update_hp_value(false)
	
	
	target_scale = Vector2(base_scale, base_scale)
	origin_point = global_position + size / 2
	absolute_origin_point = global_position + size / 2
	scale = Vector2.ONE * base_scale
	hand_scale = scale
	
	if name_is_random == true:
		operator_name = FIRST_NAMES.pick_random()
		$Name.text = operator_name
			
		#sets the role tag
	$Role.text = operative_class
	change_bg_color()
	
		#sets the stats tag based on role
	update_labels()



# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	#handles mouse movement
	if is_draggable == true:
		var tween = get_tree().create_tween()
		tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tween.tween_property(self, "global_position", get_global_mouse_position() - mouse_offset, delay * delta)
	#snaps to snap position and sets origin point
	elif is_draggable == false and snap_position != null:
		var tween = get_tree().create_tween()
		tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tween.tween_property(self, "position", snap_position - $Area2D.position, delay * delta)
		origin_point = snap_position
	#returns to origin point if new snap position is not found
	elif is_draggable == false and snap_position == null:
		var tween = get_tree().create_tween()
		tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tween.tween_property(self, "position", origin_point - $Area2D.position, delay * delta)
	
	if candidate_slot != null and is_draggable == true:
		resize_tween(delta, Vector2(target_scale * 0.7))
	else:
		resize_tween(delta, Vector2(target_scale))

func is_dead_check():
	if is_dead == true:
		queue_free()

func card_block():
	if is_dead == true:
		queue_free()
	if is_in_group("operatives_selected_for_mission"):
		is_blocked = true
		$MouseCollisionShape/PanelFront.visible = true
	else:
		is_blocked = false
		$MouseCollisionShape/PanelFront.visible = false

func random_generation(level):
	var level_modifier = level
	var classes: Array = ["Assault", "Medic", "Pilot"]
	var cost_modifier = 1.0
	operative_class = classes.pick_random()
	operator_name = FIRST_NAMES.pick_random()
	$Name.text = operator_name
	var dice_roll = randi_range(1, 10)
	var main_skill_multiplier: float = 1
	var secondary_skill_multiplier: float = 1
	#print(str(operator_name))
	#print("Первый бросок: " + str(dice_roll))
	dice_roll += level_modifier
	if dice_roll <= 1:
		var dice_roll_two = randi_range(1, 10)
		#print("Второй бросок: " + str(dice_roll_two))
		cost_modifier = 0.7
		if dice_roll_two <= 1:
			main_skill_multiplier = 0.5
			secondary_skill_multiplier = 0.5
		elif dice_roll_two >= 2 and dice_roll_two <= 5:
			main_skill_multiplier = 1
			secondary_skill_multiplier = 0.5
		elif dice_roll_two >= 6 and dice_roll_two <= 9:
			main_skill_multiplier = 0.5
			secondary_skill_multiplier = 1
		elif dice_roll_two >= 10:
			main_skill_multiplier = 1
			secondary_skill_multiplier = 1
	if dice_roll >= 2 and dice_roll <= 5:
		var dice_roll_two = randi_range(1, 10)
		#print("Второй бросок: " + str(dice_roll_two))
		cost_modifier = 1.0
		if dice_roll_two <= 1:
			main_skill_multiplier = 1
			secondary_skill_multiplier = 1
		elif dice_roll_two >= 2 and dice_roll_two <= 5:
			main_skill_multiplier = 1.5
			secondary_skill_multiplier = 1
		elif dice_roll_two >= 6 and dice_roll_two <= 9:
			main_skill_multiplier = 1
			secondary_skill_multiplier = 1.5
		elif dice_roll_two >= 10:
			main_skill_multiplier = 1.5
			secondary_skill_multiplier = 1.5
	if dice_roll >= 6 and dice_roll <= 9:
		var dice_roll_two = randi_range(1, 10)
		#print("Второй бросок: " + str(dice_roll_two))
		cost_modifier = 1.5
		if dice_roll_two <= 1:
			main_skill_multiplier = 1.5
			secondary_skill_multiplier = 1.5
		elif dice_roll_two >= 2 and dice_roll_two <= 5:
			main_skill_multiplier = 2
			secondary_skill_multiplier = 1.5
		elif dice_roll_two >= 6 and dice_roll_two <= 9:
			main_skill_multiplier = 1.5
			secondary_skill_multiplier = 2
		elif dice_roll_two >= 10:
			main_skill_multiplier = 2
			secondary_skill_multiplier = 2
	if dice_roll >= 10:
		var dice_roll_two = randi_range(1, 10)
		cost_modifier = 3
		#print("Второй бросок: " + str(dice_roll_two))
		if dice_roll_two <= 1:
			main_skill_multiplier = 2
			secondary_skill_multiplier = 2
		elif dice_roll_two >= 2 and dice_roll_two <= 5:
			main_skill_multiplier = 3
			secondary_skill_multiplier = 2
		elif dice_roll_two >= 6 and dice_roll_two <= 9:
			main_skill_multiplier = 2
			secondary_skill_multiplier = 3
		elif dice_roll_two >= 10:
			main_skill_multiplier = 3
			secondary_skill_multiplier = 3
	main_operative_stat = int(randi_range(30, 60) * main_skill_multiplier)
	secondary_operative_stat = int(randi_range(30, 60) * secondary_skill_multiplier)
	cost = (main_operative_stat + secondary_operative_stat) * cost_modifier
	update_labels()
	
func change_bg_color():
	panel_style.set_corner_radius_all(3)
	if operative_class == "Assault":
		panel_style.bg_color = Color("82000032")
	if operative_class == "Medic":
		panel_style.bg_color = Color("00820032")
	elif operative_class == "Pilot":
		panel_style.bg_color = Color("00008232")
	$Panel.add_theme_stylebox_override("panel", panel_style)

func return_to_hand() -> void:
	is_draggable = false
	is_above_slot = false

	snap_position = absolute_origin_point
	origin_point = absolute_origin_point

	if absolute_origin_point_scale != Vector2.ZERO:
		base_scale = absolute_origin_point_scale.x
		target_scale = absolute_origin_point_scale
	else:
		base_scale = hand_scale.x
		target_scale = hand_scale

	candidate_slot = null
	previous_candidate_slot = null

func update_experience(amount):
	experience += amount
	$Experience.text = "EXP: " + str(experience)
	if experience >= 10:
		$MainStatHbox/UpgradeMainStatButton.disabled = false
		$SecondaryStatHbox/UpgradeSecondaryStatButton.disabled = false
		$MainStatHbox/UpgradeMainStatButtonPlus.disabled = true
		$SecondaryStatHbox/UpgradeSecondaryStatButtonPlus.disabled = true
		if experience >= 50:
			$MainStatHbox/UpgradeMainStatButtonPlus.disabled = false
			$SecondaryStatHbox/UpgradeSecondaryStatButtonPlus.disabled = false
	else:
		$MainStatHbox/UpgradeMainStatButton.disabled = true
		$SecondaryStatHbox/UpgradeSecondaryStatButton.disabled = true
		$MainStatHbox/UpgradeMainStatButtonPlus.disabled = true
		$SecondaryStatHbox/UpgradeSecondaryStatButtonPlus.disabled = true
	
func update_labels():
	$Name.text = operator_name
	if operative_class == "Assault":
		$MainStatHbox/MainSkill.text = "Attack - " + str(main_operative_stat)
		$SecondaryStatHbox/SecondarySkill.text = "Defence - " + str(secondary_operative_stat)
	elif operative_class == "Medic":
		$MainStatHbox/MainSkill.text = "First Aid - " + str(main_operative_stat)
		$SecondaryStatHbox/SecondarySkill.text = "Combat - " + str(secondary_operative_stat)
	elif operative_class == "Pilot":
		$MainStatHbox/MainSkill.text = "Piloting - " + str(main_operative_stat)
		$SecondaryStatHbox/SecondarySkill.text = "Gunner - " + str(secondary_operative_stat)
	
func _on_upgrade_main_stat_button_pressed() -> void:
	if is_in_cursor == false:
		return
	main_operative_stat += 1
	#print("Main stat increased:" + str(main_operative_stat))
	update_experience(-10)
	update_labels()

func _on_upgrade_main_stat_button_plus_pressed() -> void:
	if is_in_cursor == false:
		return
	main_operative_stat += 5
	update_experience(-50)
	update_labels()

func _on_upgrade_secondary_stat_button_pressed() -> void:
	if is_in_cursor == false:
		return
	secondary_operative_stat += 1
	update_experience(-10)
	update_labels()
	
func _on_upgrade_secondary_stat_button_plus_pressed() -> void:
	if is_in_cursor == false:
		return
	secondary_operative_stat += 5
	update_experience(-50)
	update_labels()
	
func _on_mouse_collision_shape_mouse_entered() -> void:
	if is_blocked or is_totally_blocked:
		return
	is_in_cursor = true
	if can_change_scale == true and can_focus == true and is_totally_blocked == false:
		#$".".scale = Vector2(base_scale * 1.5, base_scale * 1.5)
		target_scale = Vector2(base_scale * 1.5, base_scale * 1.5)
		z_index = 1

func _on_mouse_collision_shape_mouse_exited() -> void:
	is_in_cursor = false
	if is_blocked == false and is_totally_blocked == false:
		
		can_be_dragged = true
		#print("exited collision shape")
		if can_change_scale == true and can_focus == true:
			#$".".scale = Vector2.ONE * base_scale
			target_scale = Vector2.ONE * base_scale
			z_index = 0

func _input(_event: InputEvent) -> void:
	#card follows the mouse
	if Input.is_action_just_pressed("left_mouse_button") and is_in_cursor == true and can_be_dragged == true and is_totally_blocked == false:
		is_draggable = true
		mouse_offset = get_global_mouse_position() - global_position
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
		can_focus = false
	if Input.is_action_just_released("left_mouse_button"):
		is_draggable = false
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		can_focus = true

	if Input.is_action_just_released("left_mouse_button") and is_above_slot == false and can_be_dragged == true and is_totally_blocked == false:
		snap_position = absolute_origin_point
		origin_point = absolute_origin_point
		#target_scale = absolute_origin_point_scale
		if absolute_origin_point_scale != Vector2.ZERO:
			target_scale = absolute_origin_point_scale
			base_scale = absolute_origin_point_scale.x
		
	#if Input.is_action_just_pressed("right_mouse_button") and is_in_cursor == true and can_change_scale == true:
		#$".".scale = Vector2(0.9, 0.9)
		#target_scale = Vector2(0.9, 0.9)
		
	if Input.is_action_just_pressed("right_mouse_button") and can_change_scale == true and is_in_cursor == true and can_focus == true and is_totally_blocked == false:
		#$".".scale = Vector2(base_scale * 1.5, base_scale * 1.5)
		target_scale = Vector2(0.9, 0.9)
		can_be_dragged = false

#handles putting a card into a slot
	if candidate_slot == null:
		return

	elif ( 
		Input.is_action_just_released("left_mouse_button") 
		and (candidate_slot.assigned_role_slot == operative_class or candidate_slot.assigned_role_slot == "Any") 
		and candidate_slot.is_occupied == false 
		and candidate_slot.card_slot_status != "inactive"
		and is_above_slot == true
		and is_blocked == false
		and is_totally_blocked == false
	):
		if previous_candidate_slot != null and previous_candidate_slot != candidate_slot and is_totally_blocked == false:
			previous_candidate_slot.is_occupied = false
			previous_candidate_slot.occupied_card_id = null
			previous_candidate_slot.operative_info.clear()
			#print("Информация об оперативнике очищена: " + str(previous_candidate_slot.operative_info))
			previous_candidate_slot.main_stat = 0
			previous_candidate_slot.secondary_stat = 0
			previous_candidate_slot.update_stats.emit()
		#handles new position of the card
		snap_position = candidate_slot.global_position + candidate_slot.size / 2
		#handles slot's variables
		candidate_slot.is_occupied = true
		candidate_slot.occupied_card_id = operative_id
		candidate_slot.main_stat = main_operative_stat
		candidate_slot.secondary_stat = secondary_operative_stat
		candidate_slot.current_card_role = operative_class
		
		#emits a signal that updates call window's stats
		candidate_slot.update_stats.emit()
		#updates base scale and applies it to the card
		base_scale = candidate_slot.slot_base_scale
		#$".".scale = Vector2(base_scale, base_scale)
		target_scale = Vector2(base_scale, base_scale)
		#checks if the slot is static and updates absolute origin point if it is
		
		candidate_slot.operative_info = {
		"name": operator_name,
		"role": operative_class,
		"health": health,
		"main_skill": main_operative_stat,
		"secondary_skill": secondary_operative_stat,
		"weapon": operative_weapon,
		"node": self
		}
		
		if candidate_slot.card_slot_status == "mission" and is_totally_blocked == false:
			add_to_group("operatives_selected_for_mission")
			#print("added to mission group")
			
			#print("Информация об оперативнике добавлена " + str(candidate_slot.operative_info))
			
		elif candidate_slot.card_slot_status == "static" and is_totally_blocked == false:
			absolute_origin_point = candidate_slot.global_position + candidate_slot.size / 2
			absolute_origin_point_scale = Vector2(candidate_slot.slot_base_scale, candidate_slot.slot_base_scale)
			remove_from_group("operatives_selected_for_mission")
			#print("removed from mission group")
		else:
			remove_from_group("operatives_selected_for_mission")
			#print("removed from mission group")
		previous_candidate_slot = candidate_slot

func _on_area_2d_area_entered(area: Area2D) -> void:
	candidate_slot = area.get_parent() as OperativeSlotArea
	is_above_slot = true
	if candidate_slot == null:
		pass
	elif candidate_slot.can_card_change_scale == true and is_totally_blocked == false:
		can_change_scale = true
	elif candidate_slot.can_card_change_scale == false and is_totally_blocked == false:
		can_change_scale = false
	if candidate_slot == null and is_totally_blocked == false:
		return

func _on_area_2d_area_exited(area: Area2D) -> void:
	var exited_slot = area.get_parent() as OperativeSlotArea
	
	if exited_slot == null and is_totally_blocked == false:
		return
	
	if candidate_slot == null and is_totally_blocked == false:
		return
	if exited_slot == candidate_slot and is_totally_blocked == false:
		candidate_slot = null
		is_above_slot = false
	#print("Changed occupied state to false in " + str(candidate_slot))
	#candidate_slot = null
	#is_above_slot = false

func move_to_slot(candidate_slot_new):
	snap_position = candidate_slot.global_position + candidate_slot.size / 2
	#handles slot's variables
	candidate_slot_new.is_occupied = true
	candidate_slot_new.occupied_card_id = operative_id
	candidate_slot_new.main_stat = main_operative_stat
	candidate_slot_new.secondary_stat = secondary_operative_stat
	candidate_slot_new.current_card_role = operative_class
	
	#emits a signal that updates call window's stats
	candidate_slot_new.update_stats.emit()
	#updates base scale and applies it to the card
	base_scale = candidate_slot_new.slot_base_scale
	#$".".scale = Vector2(base_scale, base_scale)
	target_scale = Vector2(base_scale, base_scale)
	#checks if the slot is static and updates absolute origin point if it is
	if candidate_slot_new.card_slot_status == "mission" and is_totally_blocked == false:
		add_to_group("operatives_selected_for_mission")
		#print("added to mission group")
		candidate_slot_new.operative_info = {
			"name": operator_name,
			"role": operative_class,
			"health": health,
			"main_skill": main_operative_stat,
			"secondary_skill": secondary_operative_stat,
			"weapon": operative_weapon,
			"node": self
		}
		#print("Информация об оперативнике добавлена " + str(candidate_slot.operative_info))
		
	elif candidate_slot_new.card_slot_status == "static" and is_totally_blocked == false:
		absolute_origin_point = candidate_slot_new.global_position + candidate_slot_new.size / 2
		absolute_origin_point_scale = Vector2(candidate_slot_new.slot_base_scale, candidate_slot_new.slot_base_scale)
		remove_from_group("operatives_selected_for_mission")
		#print("removed from mission group")
	else:
		remove_from_group("operatives_selected_for_mission")
		#print("removed from mission group")
	previous_candidate_slot = candidate_slot_new

func resize_tween(delta, local_target_scale: Vector2):
	var tween = get_tree().create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(self, "scale", local_target_scale, delay * delta)

func assign_starter_slot(starter_slot):
		base_scale = starter_slot.slot_base_scale
		target_scale = Vector2(base_scale, base_scale)
		snap_position = starter_slot.global_position + starter_slot.size / 2
		starter_slot.is_occupied = true
		starter_slot.occupied_card_id = operative_id
		starter_slot.main_stat = main_operative_stat
		starter_slot.secondary_stat = secondary_operative_stat
		starter_slot.current_card_role = operative_class
		#updates base scale and applies it to the card
		
		#$".".scale = Vector2(base_scale, base_scale)
		
		#checks if the slot is static and updates absolute origin point if it is
		previous_candidate_slot = starter_slot
		if starter_slot.card_slot_status == "static" and is_totally_blocked == false:
			absolute_origin_point = starter_slot.global_position + starter_slot.size / 2
			absolute_origin_point_scale = Vector2(starter_slot.slot_base_scale, starter_slot.slot_base_scale)

func update_hp_value(regen: bool):
	if regen == true:
		health += regen_rate
		if health > max_health:
			health = max_health
	$HP.text = "HP: " + str(health)
