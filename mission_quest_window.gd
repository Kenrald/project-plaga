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

var end_text_local: String = ""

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
	
	
func _on_next_button_pressed() -> void:
	var tween = get_tree().create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property($MissionEndTextWindow, "global_position", Vector2(-self.size.x, 0), 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property($MissionResultsWindow, "global_position", Vector2(-70, 0), 0.2).set_trans(Tween.TRANS_EXPO)
	tween.chain()
	tween.tween_property($MissionResultsWindow, "global_position", Vector2(0, 0), 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	#mission end text window drops down
	
	
	
func quest_end(is_stat_check):
	
	$TextQuestWindow/Choice1.disabled = true
	$TextQuestWindow/Choice2.disabled = true
	$TextQuestWindow/Choice3.disabled = true
	$TextQuestWindow/Choice4.disabled = true
	
	
	var assault_names = $MissionResultsWindow/PersonnelStatusBG/AssaultStatus
	var assault_experience = $MissionResultsWindow/PersonnelStatusBG/AssaultExperience
	
	$MissionEndTextWindow/TextBG/MissionEndText.text = end_text_local
	
	for seat_id in seats_info:
		var seat_info: Dictionary = seats_info[seat_id]

		if seat_info.get("name") == null:
			continue

		# Здесь total_xp считается для текущего места.
		var total_xp := get_seat_total_xp(seat_id, seat_info)

		var name_label: Label
		var experience_label: Label

		if seat_id == &"pilot_seat":
			name_label = $MissionResultsWindow/PersonnelStatusBG/PilotStatus/Pilot_1
			experience_label = $MissionResultsWindow/PersonnelStatusBG/PilotExperience/PilotExperienceLabel

		elif seat_id in [
			&"assault_seat_1",
			&"assault_seat_2",
			&"assault_seat_3",
			&"assault_seat_4"
		]:
			name_label = Label.new()
			experience_label = Label.new()

			# Добавляем имя и опыт в разные контейнеры,
			# но в одинаковом порядке.
			assault_names.add_child(name_label)
			assault_experience.add_child(experience_label)

		elif seat_id == &"medic_seat":
			name_label = $MissionResultsWindow/PersonnelStatusBG/MedicStatus/Medic_1
			experience_label = $MissionResultsWindow/PersonnelStatusBG/MedicExperience/MedicExperience

		elif seat_id == &"assistant_seat":
			name_label = $MissionResultsWindow/PersonnelStatusBG/MedicStatus/AssistantMedic_1
			experience_label = $MissionResultsWindow/PersonnelStatusBG/MedicExperience/AssistantMedicExperience

		else:
			continue

		var display_role: String = seat_info.get("role", "")

		if seat_id == &"assistant_seat":
			display_role = "Assistant"

		name_label.text = "%s - %s" % [
			seat_info.get("name", "Без имени"),
			display_role
		]
		experience_label.text = "+%d XP" % total_xp

	# Выдаём персонажу ровно ту сумму, которую показали на экране.
		var operative := seat_info.get("node") as OperativeCard
		if is_instance_valid(operative) and total_xp > 0:
			operative.update_experience(total_xp)
				
	calculate_patient_status()
	
	if is_stat_check == false:
		var target_size = Vector2.ZERO
		var target_larger_size = Vector2(1.1, 1.1)
		var tween = get_tree().create_tween()
		#quest window shrinks down to 0
		tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tween.tween_property($TextQuestWindow, "scale", target_larger_size, 0.1).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
		tween.chain()
		tween.tween_property($TextQuestWindow, "scale", target_size, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		#mission results window drops down off-screen
		tween.tween_property($MissionResultsWindow, "global_position", Vector2(self.size.x, 0), 0.2).set_trans(Tween.TRANS_EXPO)
		tween.chain()
		tween.tween_property($MissionResultsWindow, "global_position", Vector2(self.size.x, 0), 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		#mission end text window drops down
		tween.tween_property($MissionEndTextWindow, "global_position", Vector2(0, 70), 0.2).set_trans(Tween.TRANS_EXPO)
		tween.chain()
		tween.tween_property($MissionEndTextWindow, "global_position", Vector2(0, 0), 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		
		await tween.finished
		print($MissionResultsWindow.global_position)
	else:
		$TextQuestWindow.scale = Vector2.ZERO
		var tween = get_tree().create_tween()
		tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tween.tween_property($MissionResultsWindow, "global_position", Vector2(self.size.x, 0), 0.2).set_trans(Tween.TRANS_EXPO)
		tween.chain()
		tween.tween_property($MissionResultsWindow, "global_position", Vector2(self.size.x, 0), 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		
		tween.tween_property($MissionEndTextWindow, "global_position", Vector2(0, 70), 0.2).set_trans(Tween.TRANS_EXPO)
		tween.chain()
		tween.tween_property($MissionEndTextWindow, "global_position", Vector2(0, 0), 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	
	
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
	
	for income in mission_earnings.keys():
		scene_tree.incomes[income] = mission_earnings.get(income, 0) + mission_earnings[income]
	for expense in mission_expenses.keys():
		scene_tree.expenses[expense] = mission_expenses.get(expense, 0) + mission_expenses[expense]
	
	
	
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
		$MissionResultsWindow/PersonnelStatusBG/VIPStatus/VIP.text = "VIP - SERIOUS"
	elif patient_status >= 1 and patient_status <= 39:
		mission_earnings["Patient status critical"] = 100
		$MissionResultsWindow/PersonnelStatusBG/VIPStatus/VIP.text = "VIP - CRITICAL"
	elif patient_status <= 0:
		mission_earnings["Patient died"] = -300
		$MissionResultsWindow/PersonnelStatusBG/VIPStatus/VIP.text = "VIP - DEAD"

func get_seat_total_xp(seat_id: StringName, seat_info: Dictionary) -> int:
	var regular_xp := 0

	if seat_id == &"pilot_seat":
		regular_xp = mission_experience.get("pilot_xp", 0)

	elif seat_id in [
		&"assault_seat_1",
		&"assault_seat_2",
		&"assault_seat_3",
		&"assault_seat_4"
	]:
		regular_xp = mission_experience.get("assault_xp", 0)

	elif seat_id == &"medic_seat" or seat_id == &"assistant_seat":
		regular_xp = mission_experience.get("medic_xp", 0)

	if seat_id == &"assistant_seat":
		regular_xp = int(regular_xp / 2)

	var operative := seat_info.get("node") as OperativeCard
	var personal_bonus := 0

	if is_instance_valid(operative):
		personal_bonus = bonus_xp_by_operative_id.get(
			operative.operative_id,
			0
		)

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
		quest_end(false)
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
			var has_skill_check = choice.checked_skill != "None"
			if has_skill_check == true:
				buttons[i].add_theme_color_override("font_color", Color("ffd27a"))
				buttons[i].add_theme_color_override("font_hover_color", Color("ffd27a"))
			else:
				buttons[i].remove_theme_color_override("font_color")
				buttons[i].remove_theme_color_override("font_hover_color")
			buttons[i].text = choices[i].button_text
			buttons[i].tooltip_text = choice.cost_hint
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
		quest_end(false)
	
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
	
	end_text_local = choice.end_text
	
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
