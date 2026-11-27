class_name CombatantState
extends RefCounted


var display_name: String
var side: StringName
var health: int
var attack: int
var defence: int
var armor: int
var weapon: WeaponDefiniton
var action_cooldown: float
var cooldown_left: float

func _init(
	p_name: String, 
	p_side: StringName, 
	p_health: int,
	p_armor: int, 
	p_defence: int, 
	p_weapon: WeaponDefiniton
) -> void:
	weapon = p_weapon
	display_name = p_name
	side = p_side
	health = p_health
	armor = p_armor
	attack = weapon.weapon_damage
	defence = p_defence
	action_cooldown = weapon.weapon_cooldown
	cooldown_left = action_cooldown
	
func is_alive() -> bool:
	return health > 0
	
func take_damage(amount: int):
	health = maxi(0, health - amount)
