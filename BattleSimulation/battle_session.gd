extends Node

var sections: int = 1
var sections_enemies: Dictionary[int, int] = {1: 3, 2: 5}
var patient_status: int = 100
var enemy_count: int = 1
var kill_count: int = 0
var enemy_type = "default"

var operative_list: Array[Dictionary] = []
var combatant_list: Array[CombatantState] = []

func _ready() -> void:
	$BattleController.queue_log_message(str("\nInitiating battle session"), Color.ALICE_BLUE)
	$BattleController.queue_log_message(str("\n------------------"), Color.ALICE_BLUE)
	
	for operative in operative_list:
		if operative["role"] == "Pilot" or operative["role"] == null or operative == null:
			continue
		var operator = CombatantState.new(operative["name"], &"player", operative["health"], 10, 10, operative["main_skill"], operative["weapon"])
		combatant_list.append(operator)
		
	$BattleController.sections = sections_enemies
	$BattleController.start_battle(combatant_list)



# Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta: float) -> void:
#	pass
