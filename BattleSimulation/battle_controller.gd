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

var label_combatant: Dictionary = {}
var combatants: Array = []
var friendly_combatants: Array = []
var enemy_combatants: Array = []
var sections: Dictionary = {}
var current_section: int = 0

var battle_ended = false

@onready var battle_log = $"../BattleUI/LogBG/Log"
@onready var log_timer = $LogTimer

@export var log_message_delay = 0.05

var log_queue: Array[Dictionary] = []

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	log_timer.one_shot = true
	log_timer.timeout.connect(_on_log_timer_timeout)
	queue_log_message("\nBattle controller loaded", Color.ALICE_BLUE)

func start_battle(new_combatants: Array[CombatantState]):
	combatants += new_combatants
	for enemy in sections[current_section] - 1:
		combatants.append(add_enemy(bandit))
	for fighter: CombatantState in combatants:
		if fighter.side == &"player":
			friendly_combatants.append(fighter)
			#queue_log_message(str("\n" + fighter.display_name + " joined the fight on the friendly side!"), Color.LIGHT_GREEN)
		elif fighter.side == &"enemy":
			enemy_combatants.append(fighter)
			#queue_log_message(str("\n" + fighter.display_name + " joined the fight on the enemy side!"), Color.TOMATO)
	queue_log_message("\nBattle started", Color.ALICE_BLUE)

func start_new_section():
	var next_section = current_section
	next_section += 1
	if sections.has(next_section) == false:
		queue_log_message("\n All sections cleared!", Color.GOLD)
		battle_ended = true
		return
	current_section = next_section
	battle_ended = false
	queue_log_message("\nStarting a new section!", Color.ALICE_BLUE)
	spawn_enemies(sections[current_section], bandit)
	start_battle([])
	$"../BattleUI/Choices/NextSection".disabled = true

func spawn_enemies(number, type):
	for i in number - 1:
		combatants.append(add_enemy(type))

func _on_next_section_pressed() -> void:
	start_new_section()
	
func add_enemy(definition: EnemyDefinition) -> CombatantState:
	var rolled_health = randi_range(definition.min_health, definition.max_health)
	var rolled_attack = randi_range(definition.min_attack, definition.max_attack)
	var rolled_reflex = randi_range(definition.min_reflex, definition.max_reflex)
	var enemy_state = CombatantState.new(BANDIT_NICKNAMES.pick_random(), "", &"enemy", rolled_health, 10, 10, rolled_reflex, definition.weapon)
	return enemy_state

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	check_if_alive()
	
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
			elif fighter.side == &"enemy":
				queue_log_message(str("\n" + fighter.display_name + " attacked " + target.display_name + " for " + str(fighter.attack) + " damage!"), Color.TOMATO)
			fighter.cooldown_left = fighter.action_cooldown
			update_status_labels()
	elif battle_ended == true and current_section != sections.size():
		$"../BattleUI/Choices/NextSection".disabled = false
		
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
			queue_log_message(str("\n" + combatant.display_name + " has died!"), Color.DARK_RED)
			combatants.erase(combatant)
			if combatant.side == &"player":
				friendly_combatants.erase(combatant)
			elif combatant.side == &"enemy":
				enemy_combatants.erase(combatant)

func queue_log_message(message: String, color: Color):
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

func add_log_message(message: String, color: Color):
	battle_log.push_color(color)
	battle_log.add_text(message)
	battle_log.pop()
	
func update_status_labels():
	for combatant in friendly_combatants:
		var label = label_combatant[combatant.node_id]
		if combatant.health > 0:
			label.text = str(combatant.display_name + " - " + combatant.role + " HP: " + str(combatant.health) + "/" + str(combatant.max_health))
		elif combatant.health <= 0:
			label.text = str(combatant.display_name + " - " + combatant.role + " UNCONSCIOUS")
