class_name CombatantState
extends RefCounted


var display_name: String
var side: StringName
var health: int
var attack: int
var defence: int
var armor: int
var weapon: Dictionary
var action_cooldown: float
var cooldown_left: float

func _init(
	p_name: String, 
	p_side: StringName, 
	p_health: int,
	p_armor: int, 
	p_attack: int, 
	p_defence: int, 
	p_weapon: Dictionary, 
	p_action_cooldown: float
) -> void:
	display_name = p_name
	side = p_side
	health = p_health
	armor = p_armor
	attack = p_attack
	defence = p_defence
	weapon = p_weapon
	action_cooldown = p_action_cooldown
	cooldown_left = action_cooldown
	
func is_alive() -> bool:
	return health > 0
	
func take_damage(amount: int):
	health = maxi(0, health - amount)
