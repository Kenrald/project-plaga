extends Node

@export var battle_definition: BattleDefinition

var sections: int = 1
var sections_enemies: Dictionary = {0: 0, 1: 3, 2: 5}
var patient_status: float = 100
var enemy_count: int = 1
var kill_count: int = 0
var enemy_type = "default"
var experience_gain: int = 250

var end_text_success
var end_text_failure
var end_text: String = ""

var operative_list: Array[Dictionary] = []
var team_data: Dictionary
var combatant_list: Array[CombatantState] = []

signal battle_finished

func _ready() -> void:
	if battle_definition == null:
		push_error("BATTLE DEFINITION NOT FOUND")
	end_text_success = battle_definition.end_text_success
	end_text_failure = battle_definition.end_text_failure
	
	
	$BattleController.queue_log_message(str("\nInitiating battle session"), Color.ALICE_BLUE)
	$BattleController.queue_log_message(str("\n------------------"), Color.ALICE_BLUE)
	
	if battle_definition == null:
		push_error("BATTLE DEFINITION NOT FOUND")
		return
	
	sections_enemies = battle_definition.section_enemies
	patient_status = battle_definition.initial_patient_status
	experience_gain = battle_definition.experience_gain
	$BattleController.difficulty_check_for_medics = battle_definition.difficulty_check_for_medics
	$BattleController.patient_status_negative_modifier_on_heal = battle_definition.patient_status_negative_modifier_on_heal
	
	for operative in operative_list:
		print("CHECKING OPERATIVE - " + str(operative))
		if operative == null or operative["name"] == null:
			continue
		
		if operative["role"] == "Assault":
			var label = Label.new()
			label.text = str(operative["name"] + " - " + operative["role"] + " HP: " + str(operative["health"]) + "/" + str(operative["health"]))
			$BattleUI/ReferenceNode/AssaultOperatives/AssaultVBox.add_child(label)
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
			$BattleUI/ReferenceNode/Medics/MedicVBox.add_child(label)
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
			$BattleUI/ReferenceNode/Pilot/PilotVBox.add_child(label)
			$BattleController.label_combatant[operative["name"]] = label
			continue
		
		
	$BattleController.team_data = team_data
	$BattleController.sections = sections_enemies
	$BattleController.start_battle(combatant_list)



# Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta: float) -> void:
#	pass


func _on_finish_button_pressed() -> void:
	$MissionEndTextWindow/TextBG/MissionEndText.text = end_text
	
	var tween = get_tree().create_tween()
	
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property($BattleUI/ReferenceNode, "global_position", Vector2(0, $BattleUI/ReferenceNode.size.y), 0.1).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
	#mission results window drops down off-screen
	tween.tween_property($MissionResultsWindow, "global_position", Vector2($BattleUI/ReferenceNode.size.x, 0), 0.2).set_trans(Tween.TRANS_EXPO)
	tween.chain()
	tween.tween_property($MissionResultsWindow, "global_position", Vector2($BattleUI/ReferenceNode.size.x, 0), 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	#mission end text window drops down
	tween.tween_property($MissionEndTextWindow, "global_position", Vector2(0, 70), 0.2).set_trans(Tween.TRANS_EXPO)
	tween.chain()
	tween.tween_property($MissionEndTextWindow, "global_position", Vector2(0, 0), 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


func _on_close_button_pressed() -> void:
	battle_finished.emit()
	get_tree().paused = false
	queue_free()


func _on_next_button_pressed() -> void:
	var tween = get_tree().create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property($MissionEndTextWindow, "global_position", Vector2(-$BattleUI/ReferenceNode.size.x, 0), 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property($MissionResultsWindow, "global_position", Vector2(-70, 0), 0.2).set_trans(Tween.TRANS_EXPO)
	tween.chain()
	tween.tween_property($MissionResultsWindow, "global_position", Vector2(0, 0), 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
