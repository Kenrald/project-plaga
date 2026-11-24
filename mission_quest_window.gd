extends Control

@export var quest_definition: QuestDefinition

var mission_result_window = preload("res://mission_results_window.tscn")

var current_node_id: StringName
var mission_score: int = 0
var current_node: QuestNode
var total_earnings: int = 0
var total_expenses: int = 0
var patient_status: int = 100

var mission_earnings: Dictionary[String, int] = {}
var mission_expenses: Dictionary[String, int] = {}
var mission_experience: Dictionary[String, int] = {"pilot_xp": 0, "assault_xp": 0, "medic_xp": 0}
var bonus_xp_by_operative_id: Dictionary[int, int] = {}


var seats_info: Dictionary

signal quest_finished(final_score: int, result_name: String)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:	
	print(str(seats_info))
	
	$TextQuestWindow/Choice1.pressed.connect(_on_choice_pressed.bind(0))
	$TextQuestWindow/Choice2.pressed.connect(_on_choice_pressed.bind(1))
	$TextQuestWindow/Choice3.pressed.connect(_on_choice_pressed.bind(2))
	$TextQuestWindow/Choice4.pressed.connect(_on_choice_pressed.bind(3))
	
	current_node_id = quest_definition.start_node_id
	current_node = find_node(current_node_id)
	
	if current_node == null:
		push_error("Не найден начальный узел квеста: " + str(current_node_id))
		return
		
	show_current_node()
	
func quest_end():
	
	$TextQuestWindow/Choice1.disabled = true
	$TextQuestWindow/Choice2.disabled = true
	$TextQuestWindow/Choice3.disabled = true
	$TextQuestWindow/Choice4.disabled = true
	
	apply_individual_bonus_xp()
	
	for seat in seats_info:
		if seat == "pilot_seat":
			if seats_info[&"pilot_seat"]["name"] == null:
				continue
			else: 
				$MissionResultsWindow/PersonnelStatusBG/PilotStatus/Pilot_1.text = str(seats_info[&"pilot_seat"]["name"]) + " - Pilot"
		if seat == "assault_seat_1" or "assault_seat_2" or "assault_seat_3" or "assault_seat_4":
			if seats_info[seat]["role"] == "Assault":
				var label = Label.new()
				label.text = str(seats_info[seat]["name"] + " - Assault")
				$MissionResultsWindow/PersonnelStatusBG/AssaultStatus.add_child(label)
		if seat == "medic_seat":
			if seats_info[&"medic_seat"]["name"] == null:
				pass
			else: 
				$MissionResultsWindow/PersonnelStatusBG/MedicStatus/Medic_1.text = str(seats_info[&"medic_seat"]["name"]) + " - Medic"
		if seat == "assistant_medic":
			if seats_info[&"assistant_seat"]["name"] == null:
				pass
			else: 
				$MissionResultsWindow/PersonnelStatusBG/MedicStatus/AssistantMedic_1.text = str(seats_info[&"assistant_seat"]["name"]) + " - Assistant"
	
	for exp in mission_experience:
		print(str(mission_experience[exp]))
		if exp == null:
			continue
		if exp == "pilot_xp":
			var pilot_xp = int(mission_experience[exp])
			seats_info[&"pilot_seat"]["node"].update_experience(pilot_xp)
			$MissionResultsWindow/PersonnelStatusBG/PilotExperience/PilotExperienceLabel.text = "+" + str(pilot_xp)
		if exp == "assault_xp":
			var assault_xp = int(mission_experience[exp])
			for child in $MissionResultsWindow/PersonnelStatusBG/AssaultStatus.get_children():
				var assault_slots = $MissionResultsWindow/PersonnelStatusBG/AssaultStatus.get_child_count()
				var label = Label.new()
				label.name = "AssaultExperience"
				label.text = str("+" + str(assault_xp))
				$MissionResultsWindow/PersonnelStatusBG/AssaultExperience.add_child(label)
			for seat in seats_info:
				if seats_info[seat]["role"] == "Assault":
					seats_info[seat]["node"].update_experience(assault_xp)
		if exp == "medic_xp":
			var medic_xp = int(mission_experience[exp])
			$MissionResultsWindow/PersonnelStatusBG/MedicExperience/MedicExperience.text = str("+" + str(medic_xp))
			var assistant_medic_seat = seats_info[&"assistant_seat"]
			seats_info[&"medic_seat"]["node"].update_experience(medic_xp)
			if assistant_medic_seat["name"] == null:
				continue
			elif assistant_medic_seat != null:
				var assistant_xp = int(medic_xp / 2)
				$MissionResultsWindow/PersonnelStatusBG/MedicExperience/AssistantMedicExperience.text = str("+" + str(medic_xp))
				seats_info[&"assistant_seat"]["node"].update_experience(assistant_xp)
				
	calculate_patient_status()
	
	var target_size = Vector2.ZERO
	var target_larger_size = Vector2(1.1, 1.1)
	var tween = get_tree().create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property($TextQuestWindow, "scale", target_larger_size, 0.1).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
	tween.chain()
	tween.tween_property($TextQuestWindow, "scale", target_size, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

	tween.tween_property($MissionResultsWindow, "global_position", Vector2(0, 70), 0.2).set_trans(Tween.TRANS_EXPO)
	tween.chain()
	tween.tween_property($MissionResultsWindow, "global_position", Vector2.ZERO, 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	get_net_earnings()

	add_money_labels($MissionResultsWindow/MoneyResults/EarningsTable, mission_earnings, "+")
	add_money_labels($MissionResultsWindow/MoneyResults/ExpensesTable, mission_expenses, "-")
	$MissionResultsWindow/MoneyResults/Total.text = str("Total: $" + str(total_earnings - total_expenses))
	
	var scene_tree = get_tree().current_scene
	if scene_tree == null:
		return
	elif scene_tree.name == "world":
		scene_tree.money += total_earnings - total_expenses
		scene_tree.update_money()
	else:
		push_error("world scene not found when updating money counter")
	
func get_net_earnings() -> int:
	total_earnings = 0
	total_expenses = 0
	
	for source: String in mission_earnings.keys():
		total_earnings += mission_earnings[source]
	for source: String in mission_expenses.keys():
		total_expenses += mission_expenses[source]
	return total_earnings - total_expenses


		#var new_expenses_label = Label.new()
		#new_earnings_label.text
		#$MissionResultsWindow/MoneyResults/ExpensesTable.add_child(new_earnings_label)

func calculate_patient_status():
	print("PATIENT STATUS: " + str(patient_status))
	if patient_status >= 90:
		mission_earnings["Patient survived"] = 500
		$MissionResultsWindow/PersonnelStatusBG/VIPStatus/VIP.text = "VIP - SURVIVED"
	elif patient_status >= 70 and patient_status <= 89:
		mission_earnings["Patient lightly wounded"] = 350
		$MissionResultsWindow/PersonnelStatusBG/VIPStatus/VIP.text = "VIP - LIGHT WOUNDS"
	elif patient_status >= 40 and patient_status <= 69:
		mission_earnings["Patient seriously wounded"] = 150
		$MissionResultsWindow/PersonnelStatusBG/VIPStatus/VIP.text = "VIP - WOUNDED"
	elif patient_status >= 1 and patient_status <= 39:
		mission_earnings["Patient status critical"] = 100
		$MissionResultsWindow/PersonnelStatusBG/VIPStatus/VIP.text = "VIP - CRITICAL"
	elif patient_status <= 0:
		mission_earnings["Patient died"] = -300
		$MissionResultsWindow/PersonnelStatusBG/VIPStatus/VIP.text = "VIP - DEAD"

func get_seat_total_xp(seat_id: StringName, seat_info: Dictionary) -> int:
	var regular_xp := 0
	var role = seats_info.get("role", "")
	
	match role:
		"Pilot":
			regular_xp = mission_experience.get("pilot_xp", 0)
		"Assault":
			regular_xp = mission_experience.get("assault_xp", 0)
		"Medic":
			regular_xp = mission_experience.get("medic_xp", 0)
			
	if seat_id == &"assistant_seat":
		regular_xp == int(regular_xp / 2)
		
	var operative := seat_info.get("node") as OperativeCard
	var personal_bonus = 0
	
	if is_instance_valid(operative):
		personal_bonus = bonus_xp_by_operative_id.get(operative.operative_id, 0)
		
	return regular_xp + personal_bonus


func _on_close_button_pressed() -> void:
	get_tree().paused = false
	quest_finished.emit()
	queue_free()

func apply_choices_finances(choice):
	for source: String in choice.earnings.keys():
		var amount: int = choice.earnings[source]
		mission_earnings[source] = mission_earnings.get(source, 0) + amount


	for source: String in choice.expenses.keys():
		var amount: int = choice.expenses[source]
		mission_expenses[source] = mission_expenses.get(source, 0) + amount

func apply_choices_experience(choice):
	for source: String in choice.experience.keys():
		var amount: int = choice.experience[source]
		mission_experience[source] = mission_experience.get(source, 0) + amount

func apply_choices_patient_status(choice):
	for change: int in choice.patient_status_change:
		patient_status += change

func _process(delta: float) -> void:
	pass

func show_current_node():

	if current_node == null:
		return
	if current_node.is_ending == true:
		quest_end()
		return
	var choices = current_node.choices
	var buttons = [
		$TextQuestWindow/Choice1,
		$TextQuestWindow/Choice2,
		$TextQuestWindow/Choice3,
		$TextQuestWindow/Choice4
	]
	

	
	$TextQuestWindow/SituationText.text = current_node.description

	for i in range(buttons.size()):
		if i < choices.size():
			var choice: QuestChoice = choices[i]
			buttons[i].text = choices[i].button_text
			var candidate_info := find_best_operative(choices[i])
			buttons[i].disabled = (choice.checked_skill != "None" and candidate_info.is_empty())
			buttons[i].show()
		else:
			buttons[i].hide()
			
		



func add_money_labels(container, amounts, sign):
	#print("starting adding labels")
	#print(amounts)
	for source: String in amounts.keys():
		#print("label_added")
		var amount = amounts[source]
		
		var label = Label.new()
		label.text = source + ": " + sign + "$" + str(amount)
		container.add_child(label)
	
	
	
func find_node(id) -> QuestNode:
	for quest_node in quest_definition.nodes:
		if quest_node.node_id == id:
			return quest_node
			
	return

func find_best_operative(choice: QuestChoice) -> Dictionary:
	if choice.checked_skill == "none":
		return {}
	
	var best_info: Dictionary = {}
	var best_skill: int = -1

	for seats_info_variant in seats_info.values():
		var seat_info := seats_info_variant as Dictionary
		if seat_info.is_empty():
			continue
		if seat_info.get("node") == null:
			continue
		if choice.required_role != "Any":
			if seat_info.get("role") != choice.required_role:
				continue
				
		var skill := int(seat_info.get(choice.checked_skill, 0))
		if skill >= choice.minimum_skill and skill > best_skill:
			best_skill = skill
			best_info = seat_info
	return best_info

func apply_individual_bonus_xp() -> void:
	for seat_info_variant in seats_info.values():
		var seat_info := seat_info_variant as Dictionary
		var operative := seat_info.get("node") as OperativeCard

		if not is_instance_valid(operative):
			continue

		var xp: int = bonus_xp_by_operative_id.get(operative.operative_id, 0)
		if xp > 0:
			operative.update_experience(xp)

func _on_choice_pressed(button_index: int):
	
	#print(current_node.is_ending)
	
	if current_node == null:
		return

	#print("Нажата кнопка: ", button_index)
	#print("Текущий этап: ", current_node.node_id)
	#print("Вариантов на этапе: ", current_node.choices.size())


	if current_node.is_ending == true:
		quest_end()
	
	if button_index >= current_node.choices.size():
		return
	
	var choice: QuestChoice = current_node.choices[button_index]
	var recepient_info := find_best_operative(choice)
	
	if choice.checked_skill != "None" and recepient_info.is_empty():
		return
	
	#print("Выбран вариант: ", choice.button_text)
	#print("Доходы выбора: ", choice.earnings)
	#print("Расходы выбора: ", choice.expenses)
	
	mission_score += choice.score_change
	apply_choices_finances(choice)
	apply_choices_experience(choice)
	apply_choices_patient_status(choice)
	
	#print("Накопленные доходы: ", mission_earnings)
	#print("Накопленные расходы: ", mission_expenses)
	
	if choice.bonus_xp > 0 and not recepient_info.is_empty():
		var operative := recepient_info.get("node") as OperativeCard
		
		if is_instance_valid(operative):
			var id: int = operative.operative_id
			bonus_xp_by_operative_id[id] = (
				bonus_xp_by_operative_id.get(id, 0) + choice.bonus_xp
			)
	
	current_node_id = choice.next_node_id
	current_node = find_node(current_node_id)
	
	if current_node == null:
		push_error("Не найден начальный узел квеста: " + str(current_node_id))
		return
	show_current_node()
