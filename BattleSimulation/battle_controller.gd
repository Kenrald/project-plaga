extends Node

const ASSAULT_RIFLE: WeaponDefiniton = preload("res://Items/Weapons/assault_rifle.tres")
const SHOTGUN: WeaponDefiniton = preload("res://Items/Weapons/shotgun.tres")
const PISTOL: WeaponDefiniton = preload("res://Items/Weapons/pistol.tres")

const bandit: EnemyDefinition = preload("res://BattleSimulation/enemies/bandit.tres")

const BANDIT_NICKNAMES: Array[String] = [
	"Rusty",
	"Knuckles",
	"One-Eye",
	"Ratface",
	"Sly",
	"Viper",
	"Blacktooth",
	"Crow",
	"Scar",
	"Grim",
	"Weasel",
	"Mad Dog",
	"Shiv",
	"Dusty",
	"Ironjaw",
	"Bitter",
	"Cinder",
	"Two-Coins",
	"Deadeye",
	"Gutter"
]

#the more - the less the negative effect of healing will be
@export var patient_status_negative_modifier_on_heal = 100
@export var difficulty_check_for_medics = 100

var mission_earnings: Dictionary[String, int] = {}
var mission_expenses: Dictionary[String, int] = {}
var label_combatant: Dictionary = {}
var combatants: Array = []
var friendly_combatants: Array = []
var downed_combatants: Array = []
var stabilized_combatants: Array = []
var enemy_combatants: Array = []
var sections: Dictionary = {}
var team_data: Dictionary
var current_section: int = 0
var patient_status: float = 100.0

var quest_ended = false
var battle_ended = false
var battle_active = false

@onready var battle_log = $"../BattleUI/ReferenceNode/LogBG/Log"
@onready var log_timer = $LogTimer
@onready var world = get_tree().current_scene

@export var log_message_delay = 0.05

var log_queue: Array[Dictionary] = []

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	await get_tree().process_frame
	print("SECTION INFO: " + str(sections))
	log_timer.one_shot = true
	log_timer.timeout.connect(_on_log_timer_timeout)
	queue_log_message("\nBattle controller loaded", Color.ALICE_BLUE)

func start_battle(new_combatants: Array[CombatantState]):
	current_section = 0
	combatants.clear()
	friendly_combatants.clear()
	enemy_combatants.clear()
	
	if sections.has(current_section) == false:
		push_error("No section data found in SECTIONS")
		return
		
	for fighter: CombatantState in new_combatants:
		add_combatant(fighter)
	
	battle_active = false
			
	$"../BattleUI/ReferenceNode/Choices/NextSection".disabled = false
	queue_log_message("\nBattle started", Color.ALICE_BLUE)

func add_combatant(fighter: CombatantState):
	combatants.append(fighter)
	
	if fighter.side == &"player":
		friendly_combatants.append(fighter)
	elif fighter.side == &"enemy":
		enemy_combatants.append(fighter)

func start_new_section():
	for combatant in combatants:
		combatant.cooldown_left = combatant.action_cooldown
	var next_section = current_section + 1
	
	if sections.has(next_section) == false:
		queue_log_message("\n All sections cleared!", Color.GOLD)
		battle_ended = true
		$"../BattleUI/ReferenceNode/Choices/NextSection".disabled = true
		$"../BattleUI/ReferenceNode/Choices/HealButton".disabled = true
		on_final_section_reached()
		return
	
	current_section = next_section
	battle_ended = false
	queue_log_message("\nStarting a new section!", Color.ALICE_BLUE)
	for combatant in enemy_combatants:
		combatants.erase(combatant)
	enemy_combatants.clear()
	
	spawn_enemies(sections[current_section], $"..".battle_definition.enemy_definition)
	$"../BattleUI/ReferenceNode/Choices/NextSection".disabled = true
	$"../BattleUI/ReferenceNode/Choices/HealButton".disabled = true
	$"../BattleUI/ReferenceNode/Choices/StabilizeButton".disabled = true

func spawn_enemies(number: int, type: EnemyDefinition):
	for i in range(number):
		var enemy = add_enemy(type)
		add_combatant(enemy)


func _on_next_section_pressed() -> void:
	start_new_section()
	
func add_enemy(definition: EnemyDefinition) -> CombatantState:
	var rolled_health = randi_range(definition.min_health, definition.max_health)
	#var rolled_attack = randi_range(definition.min_attack, definition.max_attack)
	var rolled_reflex = randi_range(definition.min_reflex, definition.max_reflex)
	var enemy_state = CombatantState.new(BANDIT_NICKNAMES.pick_random(), "", &"enemy", rolled_health, 10, 10, rolled_reflex, definition.weapon)
	return enemy_state

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	check_if_alive()
	update_status_labels()
	
	if friendly_combatants.is_empty() == true or enemy_combatants.is_empty() == true:
		battle_ended = true
	
	if battle_ended == false:
		for fighter: CombatantState in combatants:
			if fighter.is_alive() == false:
				continue
			
			if fighter.cooldown_left > 0.0:
				fighter.cooldown_left = maxf(0.0, fighter.cooldown_left - delta)
			
			if fighter.cooldown_left > 0.0:
				continue
			
			var target = find_target_for(fighter)
			if target == null:
				queue_log_message("\nBattle ended!", Color.GOLD)
				battle_ended = true
				return
			target.take_damage(fighter.attack)
			if fighter.side == &"player":
				queue_log_message(str("\n" + fighter.display_name + " attacked " + target.display_name + " for " + str(fighter.attack) + " damage!"), Color.LIGHT_GREEN)
				mission_expenses["Ammunition"] = mission_expenses.get("Ammunition", 0) + fighter.weapon.cost_per_round
			elif fighter.side == &"enemy":
				queue_log_message(str("\n" + fighter.display_name + " attacked " + target.display_name + " for " + str(fighter.attack) + " damage!"), Color.TOMATO)
			fighter.cooldown_left = fighter.action_cooldown
			
	
		patient_status -= delta
		update_status_labels()
	
	elif battle_ended == true and current_section != sections.size() and quest_ended == false:
		$"../BattleUI/ReferenceNode/Choices/NextSection".disabled = false
		$"../BattleUI/ReferenceNode/Choices/HealButton".disabled = false
		if not downed_combatants.is_empty():
			$"../BattleUI/ReferenceNode/Choices/StabilizeButton".disabled = false
		
	
func find_target_for(combatant) -> CombatantState:
	var possible_targets: Array[CombatantState] = []
	
	if combatant.side == &"enemy":
		for fighter in friendly_combatants:
			if fighter.is_alive() == true:
				possible_targets.append(fighter)
	elif combatant.side == &"player":
		for fighter in enemy_combatants:
			if fighter.is_alive() == true:
				possible_targets.append(fighter)
	
	if possible_targets.is_empty() == true:
		return null
	for target in possible_targets:
		if target.health <= combatant.attack:
			return target
	return possible_targets.pick_random()

func check_if_alive():
	for combatant in combatants:
		var is_alive = combatant.is_alive()
		if is_alive == false:
			if combatant.side == &"player":
				queue_log_message(str("\n" + combatant.display_name + " is unconscious!"), Color.DARK_RED)
				friendly_combatants.erase(combatant)
				combatants.erase(combatant)
				downed_combatants.append(combatant)
			elif combatant.side == &"enemy":
				queue_log_message(str("\n" + combatant.display_name + " has died!"), Color.DARK_RED)
				combatants.erase(combatant)
				enemy_combatants.erase(combatant)

func queue_log_message(message: String, color):
	log_queue.append({"message": message, "color": color})
	
	if log_timer.is_stopped() == true:
		show_next_log_message()
		
func show_next_log_message():
	if log_queue.is_empty() == true:
		return
		
	var entry: Dictionary = log_queue.pop_front()
	add_log_message(entry["message"], entry["color"])
	

	log_timer.start(log_message_delay)

func _on_log_timer_timeout():
	show_next_log_message()

func add_log_message(message: String, color):
	if color != null:
		battle_log.push_color(color)
		battle_log.add_text(message)
		battle_log.pop()
	elif color == null:
		battle_log.append_text(message)
	
func update_status_labels():
	for combatant in friendly_combatants:
		var label = label_combatant[combatant.node_id]
		if combatant.health > 0:
			label.text = str(combatant.display_name + " - " + combatant.role + " HP: " + str(combatant.health) + "/" + str(combatant.max_health))
		elif combatant.health <= 0:
			label.text = str(combatant.display_name + " - " + combatant.role + " UNCONSCIOUS")
	
	for combatant in stabilized_combatants:
		var label = label_combatant[combatant.node_id]
		label.text = str(combatant.display_name + " - " + combatant.role + " STABILIZED")
	
	
	var enemy_count = 0
	for combatant in enemy_combatants:
		enemy_count += 1
	$"../BattleUI/ReferenceNode/StatisticsTable/EnemyCounter".text = "Enemies left: " + str(enemy_count)
	
	#patient status label
	var patient_status_label: String
	if patient_status <= 0:
		patient_status_label = "DEAD"
	elif patient_status <= 15:
		patient_status_label = "CRITICAL"
	elif patient_status <= 40:
		patient_status_label = "SERIOUS"
	elif patient_status <= 70:
		patient_status_label = "DECLINING"
	elif patient_status <= 100:
		patient_status_label = "GUARDED"
	$"../BattleUI/ReferenceNode/StatisticsTable/PatientStatus".text = "Patient status: " + str(patient_status_label)

func on_final_section_reached():
	quest_ended = true
	calculate_patient_status()
	get_net_earnings()
	
	for combatant in friendly_combatants:
		var label = Label.new()
		var exp_label = Label.new()
		exp_label.text = "+" + str($"..".experience_gain)
		if combatant.health < combatant.max_health:
			label.text = str(combatant.display_name) + " - WOUNDED"
		elif combatant.health >= combatant.max_health:
			label.text = str(combatant.display_name) + " - STABLE"
		
		if combatant.role == "Assault":
			$"../MissionResultsWindow/PersonnelStatusBG/AssaultStatus".add_child(label)
			$"../MissionResultsWindow/PersonnelStatusBG/AssaultExperience".add_child(exp_label)
		elif combatant.role == "Medic":
			$"../MissionResultsWindow/PersonnelStatusBG/MedicStatus".add_child(label)
			$"../MissionResultsWindow/PersonnelStatusBG/MedicExperience".add_child(exp_label)
		
		#updates experience of the selected operator
		var node = combatant.node_id
		node.update_experience($"..".experience_gain)
	
	
	$"../BattleUI/ReferenceNode/Choices/NextSection".disabled = true
	$"../BattleUI/ReferenceNode/Choices/HealButton".disabled = true
	$"../BattleUI/ReferenceNode/Choices/StabilizeButton".disabled = true
	var assault_names: Array
	var medic_names: Array
	var overall_first_aid_stat
	if team_data.is_empty():
		push_error("TEAM DATA NOT FOUND WHEN CALCULATING BATTLE RESULTS")
		overall_first_aid_stat = 0
	else:
		overall_first_aid_stat = team_data["medic_first_aid"]
	for combatant in friendly_combatants:
		if combatant.role == "Assault":
			assault_names.append(combatant.display_name)
		elif combatant.role == "Medic":
			medic_names.append(combatant.display_name)
	
	if assault_names.is_empty():
		assault_names.append("Gaben")
	if medic_names.is_empty():
		medic_names.append("Gaben")
	
	queue_log_message(str(str("\n[color=#CD5C5C]" + assault_names.pick_random() + "[/color] - ") + "[color=#F0F8FF]Visuals on the patient, securing perimeter...[/color]"), null)
	log_message_delay = 1.0
	for i in range(3):
		queue_log_message("\n...", Color.ALICE_BLUE)
	queue_log_message(str(str("\n[color=#CD5C5C]" + assault_names.pick_random() + "[/color] - ") + "[color=#F0F8FF]Secured, area ready for medical procedures.[/color]"), null)
	queue_log_message("\n...", Color.ALICE_BLUE)
	queue_log_message(str(str("\n[color=#98FB98]" + medic_names.pick_random() + "[/color] - ") + "[color=#F0F8FF]Preparing for medical intrusion... Administering aid...[/color]"), null)
	for i in range(2):
		queue_log_message("\n...", Color.ALICE_BLUE)
	var winning_score = overall_first_aid_stat + patient_status
	#WIN
	if winning_score >= difficulty_check_for_medics:
		queue_log_message(str(str("\n[color=#98FB98]" + medic_names.pick_random() + "[/color] - ") + "[color=#F0F8FF]Patient successfully stabilized and ready for transport, awaiting evac.[/color]"), null)
		$"../BattleUI/ReferenceNode/BattleAbilities/FinishButton".disabled = false
		$"..".end_text = $"..".end_text_success
		$"../MissionEndTextWindow/MissionResultText".text = "SUCCESS"
		
		for item in mission_expenses:
			var label = Label.new()
			label.text = item + " - $" + str(-mission_expenses[item])
			$"../MissionResultsWindow/MoneyResults/ExpensesTable".add_child(label)
		for item in mission_earnings:
			var label = Label.new()
			label.text = item + " - $" + str(mission_earnings[item])
			$"../MissionResultsWindow/MoneyResults/EarningsTable".add_child(label)
			
	#LOSE
	elif  winning_score < difficulty_check_for_medics:
		queue_log_message(str(str("\n[color=#98FB98]" + medic_names.pick_random() + "[/color] - ") + "[color=#F0F8FF]Shit! We lost him. Patient unresponsive to administered aid, declaring death on site.[/color]"), null)
		$"../BattleUI/ReferenceNode/BattleAbilities/FinishButton".disabled = false
		$"..".end_text = $"..".end_text_failure
		$"../MissionEndTextWindow/MissionResultText".text = "FAILURE"
		
		for item in mission_expenses:
			var label = Label.new()
			label.text = item + " - $" + str(-mission_expenses[item])
			$"../MissionResultsWindow/MoneyResults/ExpensesTable".add_child(label)
		for item in mission_earnings:
			var label = Label.new()
			label.text = item + " - $" + str(mission_earnings[item])
			$"../MissionResultsWindow/MoneyResults/EarningsTable".add_child(label)
	
	for expense in mission_expenses:
		world.expenses[expense] = world.expenses.get(expense, 0) + mission_expenses[expense]
	
	for income in mission_earnings:
		world.incomes[income] = world.incomes.get(income, 0) + mission_earnings[income]
	
	for operative in downed_combatants:
		var dice = 10
		var difficulty_check = 5
		var success = 0
		var failure = 0
		var dice_result = randi_range(1, dice)
		if dice_result >= difficulty_check:
			success += 1
		elif dice_result < difficulty_check:
			failure += 1
		
		if success >= 3:
			downed_combatants.erase(operative)
			stabilized_combatants.append(operative)
			print("OPERATIVE SURVIVED")
		elif failure >= 3:
			operative["is_dead"] = true
			var operative_node = operative["node_id"]
			operative_node.is_dead = operative["is_dead"]
			operative_node.is_dead_check()
			print("OPERATIVE DIED")
	
	
	for operative in stabilized_combatants:
		operative["health"] = 1
		
		
	for operative in friendly_combatants:
		if not "node_id" in operative:
			continue
		var operative_node = operative["node_id"]
		operative_node.health = operative["health"]


func calculate_patient_status():
	print("PATIENT STATUS: " + str(patient_status))
	if patient_status >= 90:
		mission_earnings["Patient survived"] = 500
		$"../MissionResultsWindow/PersonnelStatusBG/VIPStatus/VIP".text = "VIP - STABLE"
	elif patient_status >= 70 and patient_status <= 89:
		mission_earnings["Patient lightly wounded"] = 350
		$"../MissionResultsWindow/PersonnelStatusBG/VIPStatus/VIP".text = "VIP - DECLINING"
	elif patient_status >= 40 and patient_status <= 69:
		mission_earnings["Patient seriously wounded"] = 150
		$"../MissionResultsWindow/PersonnelStatusBG/VIPStatus/VIP".text = "VIP - SERIOUS"
	elif patient_status >= 1 and patient_status <= 39:
		mission_earnings["Patient status critical"] = 100
		$"../MissionResultsWindow/PersonnelStatusBG/VIPStatus/VIP".text = "VIP - CRITICAL"
	elif patient_status <= 0:
		mission_earnings["Patient died"] = -300
		$"../MissionResultsWindow/PersonnelStatusBG/VIPStatus/VIP".text = "VIP - DEAD"

func get_net_earnings():
	var total_earnings = 0
	var total_expenses = 0
	
	for source: String in mission_earnings.keys():
		total_earnings += mission_earnings[source]
	for source: String in mission_expenses.keys():
		total_expenses += mission_expenses[source]
	$"../MissionResultsWindow/MoneyResults/Total".text = "TOTAL: $" + str((total_earnings - total_expenses))
	if world.money != null:
		world.money += (total_earnings - total_expenses)
		world.update_money()


func _on_heal_button_pressed() -> void:
	if friendly_combatants.is_empty() == true:
		return
	var weakest_operator: CombatantState = friendly_combatants[0]
	for combatant in friendly_combatants:
		if combatant.health < weakest_operator.health:
			weakest_operator = combatant
			
	if weakest_operator.health == weakest_operator.max_health:
		queue_log_message("\nAll operatives at max health", Color.AQUAMARINE)
		return
			
	var medic_healing_stat: int
	for combatant in combatants:
		if combatant.role == "Medic":
			medic_healing_stat = combatant.main_stat
			
	weakest_operator.health += medic_healing_stat / 4
	if weakest_operator.health > weakest_operator.max_health:
		weakest_operator.health = weakest_operator.max_health
	
	patient_status -= (400 - medic_healing_stat) / patient_status_negative_modifier_on_heal


func _on_stabilize_button_pressed() -> void:
	if downed_combatants.is_empty():
		$"../BattleUI/ReferenceNode/Choices/StabilizeButton".disabled = true
		return
	var operative = downed_combatants.pick_random()
	downed_combatants.erase(operative)
	stabilized_combatants.append(operative)
	queue_log_message("\n" + str(operative.display_name) + " was stabilized!", Color.AQUAMARINE)
	operative["health"] = 1
	
	var medic_healing_stat: int
	for combatant in combatants:
		if combatant.role == "Medic":
			medic_healing_stat = combatant.main_stat
	patient_status -= (400 - medic_healing_stat) / patient_status_negative_modifier_on_heal

	update_status_labels()
	if downed_combatants.is_empty():
		$"../BattleUI/ReferenceNode/Choices/StabilizeButton".disabled = true
