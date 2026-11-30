extends Node

var sections: int = 1
var sections_enemies: Dictionary[int, int] = {0: 0, 1: 3, 2: 5, 999: 0}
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
		if operative["name"] == null or operative == null:
			continue
		
		if operative["role"] == "Assault":
			var label = Label.new()
			label.text = str(operative["name"] + " - " + operative["role"] + " HP: " + str(operative["health"]) + "/" + str(operative["health"]))
			$BattleUI/AssaultOperatives/AssaultVBox.add_child(label)
			$BattleController.label_combatant[operative["node"]] = label
			var operator = CombatantState.new(operative["name"], operative["role"], &"player", operative["health"], 10, 10, operative["main_skill"], operative["weapon"])
			operator.node_id = operative["node"]
			operator.main_stat = operative["main_skill"]
			operator.secondary_stat = operative["secondary_skill"]
			combatant_list.append(operator)
			continue
		
		if operative["role"] == "Medic":
			var label = Label.new()
			label.text = str(operative["name"] + " - " + operative["role"] + " HP: " + str(operative["health"]) + "/" + str(operative["health"]))
			$BattleUI/Medics/MedicVBox.add_child(label)
			$BattleController.label_combatant[operative["node"]] = label
			var operator = CombatantState.new(operative["name"], operative["role"], &"player", operative["health"], 10, 10, operative["secondary_skill"], operative["weapon"])
			operator.node_id = operative["node"]
			operator.main_stat = operative["main_skill"]
			operator.secondary_stat = operative["secondary_skill"]
			combatant_list.append(operator)
			continue
		
		if operative["role"] == "Pilot":
			var label = Label.new()
			label.text = str(operative["name"] + " - " + operative["role"])
			$BattleUI/Pilot/PilotVBox.add_child(label)
			$BattleController.label_combatant[operative["name"]] = label
			continue
		
		
	$BattleController.sections = sections_enemies
	$BattleController.start_battle(combatant_list)



# Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta: float) -> void:
#	pass
