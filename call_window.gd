extends Control

#assault squad total stats
var assault_squad_attack_stat : int = 0
var assault_squad_defence_stat : int = 0
#pilot total stats
var pilot_total_piloting_stat : int = 0
var pilot_total_gunner_stat : int = 0
#medic squad total stats (Medic + Assistant Medic)
var medic_total_first_aid_stat : int = 0
var medic_total_combat_stat : int = 0

var chosen_av: String = ""
var av_stats: Dictionary = {
	"av_maneuverability": 1,
	"av_speed": 1,
	"av_model": null
}

var at_least_one_pilot_seat_occupied = false
var at_least_one_assault_seat_occupied = false
var at_least_one_medic_seat_occupied = false

var call_sprite : Texture2D = null

@onready var card_slots: Array = [
	$HBoxContainer/card_slot, 
	$HBoxContainer/card_slot2, 
	$HBoxContainer/card_slot3, 
	$HBoxContainer/card_slot4, 
	$HBoxContainer/card_slot5, 
	$HBoxContainer/card_slot6, 
	$HBoxContainer/card_slot7
]

var seat_keys: Array = [
	"pilot_seat",
	"assault_seat_1",
	"assault_seat_2",
	"assault_seat_3",
	"assault_seat_4",
	"medic_seat",
	"assistant_seat"
]

var pilot_seat: Dictionary = {
	"name": null,
	"role": null,
	"main_skill": null,
	"secondary_skill": null,
	"node": null
}
var assault_seat_1: Dictionary = {
	"name": null,
	"role": null,
	"main_skill": null,
	"secondary_skill": null,
	"node": null
}
var assault_seat_2: Dictionary = {
	"name": null,
	"role": null,
	"main_skill": null,
	"secondary_skill": null,
	"node": null
}
var assault_seat_3: Dictionary = {
	"name": null,
	"role": null,
	"main_skill": null,
	"secondary_skill": null,
	"node": null
}
var assault_seat_4: Dictionary = {
	"name": null,
	"role": null,
	"main_skill": null,
	"secondary_skill": null,
	"node": null
}
var medic_seat: Dictionary = {
	"name": null,
	"role": null,
	"main_skill": null,
	"secondary_skill": null,
	"node": null
}
var assistant_seat: Dictionary = {
	"name": null,
	"role": null,
	"main_skill": null,
	"secondary_skill": null,
	"node": null
}
var seats: Dictionary = {
	"pilot_seat" = pilot_seat, 
	"assault_seat_1" = assault_seat_1, 
	"assault_seat_2" = assault_seat_2,
	"assault_seat_3" = assault_seat_3,
	"assault_seat_4" = assault_seat_4,
	"medic_seat" = medic_seat,
	"assistant_seat" = assistant_seat
}

signal close_requested
signal send_squad_requested(team_data: Dictionary, seats_data: Dictionary, av_data: Dictionary)

#all text
var mission_debrief_text : String = "No text detected"
var patient_status_text : String = "No text detected"
var assault_squad_stats_text : String = "Assault Squad\n\nAssault - " + str(assault_squad_attack_stat) + "\nDefence - " + str(assault_squad_defence_stat)
var pilot_stats_text : String = "Pilot Stats\n\nPiloting - " + str(assault_squad_attack_stat) + "\nGunner - " + str(assault_squad_defence_stat)
var medic_squad_stats_text : String = "Medic Stats\n\nFist Aid - " + str(assault_squad_attack_stat) + "\nCombat - " + str(assault_squad_defence_stat)

@onready var world = get_tree().current_scene

func _ready() -> void:
	update_labels()
	get_av_list()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_av_button_pressed() -> void:
	$AVList/AVOptions.visible = not $AVList/AVOptions.visible

func get_av_list():
	#finds if av type is greater than 0 and unblocks a button to assign an av
	for button in $AVList/AVOptions.get_children():
		button.disabled = true
	var av_list = world.avs_list
	for av in av_list:
		if av == "AV-1" and av_list[av] > 0:
			$AVList/AVOptions/AV1Button.disabled = false
		elif av == "AV-2" and av_list[av] > 0:
			$AVList/AVOptions/AV2Button.disabled = false
		elif av == "AV-3" and av_list[av] > 0:
			$AVList/AVOptions/AV3Button.disabled = false
			

func update_labels():
	assault_squad_stats_text = "Assault Squad\n\nAssault - " + str(assault_squad_attack_stat) + "\nDefence - " + str(assault_squad_defence_stat)
	pilot_stats_text = "Pilot Stats\n\nPiloting - " + str(pilot_total_piloting_stat) + "\nGunner - " + str(pilot_total_gunner_stat)
	medic_squad_stats_text = "Medic Stats\n\nFist Aid - " + str(medic_total_first_aid_stat) + "\nCombat - " + str(medic_total_combat_stat)
	
	#if call_sprite != null:
		#$TextureRect.texture = call_sprite
	#else:
		#pass
	
	$MissionDebriefBG/mission_debrief_label.text = mission_debrief_text
	$PatientStatusBG/patient_status_label.text = patient_status_text
	$HBoxContainer/pilot_stats_label.text = pilot_stats_text
	$HBoxContainer/medic_stats_label.text = medic_squad_stats_text
	$HBoxContainer/assault_stats_label.text = assault_squad_stats_text
	
	


func _on_close_button_pressed() -> void:
	if chosen_av != "":
		world.avs_list[chosen_av] += 1
	get_tree().paused = false
	close_requested.emit()
	queue_free()

func _on_send_squad_button_pressed() -> void:
	for i in range(card_slots.size()):
		var card_slot = card_slots[i]
		var seat_key = seat_keys[i]
		
		if card_slot == null:
			push_error("Не найден слот с индексом " + str(i))
			continue
			
		seats[seat_key] = card_slot.operative_info
		
	get_tree().paused = false
	#gathers all operatives stats
	var team_data = {
		"assault_attack": assault_squad_attack_stat,
		"assault_defence": assault_squad_defence_stat,
		"medic_first_aid": medic_total_first_aid_stat,
		"medic_combat": medic_total_combat_stat,
		"pilot_piloting": pilot_total_piloting_stat,
		"pilot_gunner": pilot_total_gunner_stat
	}

	

	send_squad_requested.emit(team_data, seats, av_stats)
	print("Отправлена информация 123: " + str(seats))
	queue_free()


func _on_card_slot_update_stats() -> void:

	
	
	if $HBoxContainer/card_slot.is_occupied == true:
		at_least_one_pilot_seat_occupied = true
	else:
		at_least_one_pilot_seat_occupied = false
		
	if $HBoxContainer/card_slot.is_occupied == true:
		at_least_one_pilot_seat_occupied = true
	else:
		at_least_one_pilot_seat_occupied = false
	
	if ($HBoxContainer/card_slot2.is_occupied == true 
	or $HBoxContainer/card_slot3.is_occupied == true
	or $HBoxContainer/card_slot4.is_occupied == true
	or $HBoxContainer/card_slot5.is_occupied == true):
		at_least_one_assault_seat_occupied = true
		#print(at_least_one_assault_seat_occupied)
	else:
		at_least_one_assault_seat_occupied = false
		#print(at_least_one_assault_seat_occupied)
	
	if $HBoxContainer/card_slot6.is_occupied == true:
		at_least_one_medic_seat_occupied = true
	else:
		at_least_one_medic_seat_occupied = false
		
	if at_least_one_pilot_seat_occupied == true and at_least_one_assault_seat_occupied == true and at_least_one_medic_seat_occupied == true and av_stats["av_model"] != null:
		$SendSquadButton.disabled = false
		
	medic_total_first_aid_stat = $HBoxContainer/card_slot6.main_stat + ($HBoxContainer/card_slot7.main_stat / 2)
	medic_total_combat_stat = $HBoxContainer/card_slot6.secondary_stat + $HBoxContainer/card_slot7.secondary_stat
	
	if at_least_one_assault_seat_occupied:
		assault_squad_attack_stat = ($HBoxContainer/card_slot2.main_stat + $HBoxContainer/card_slot3.main_stat + $HBoxContainer/card_slot4.main_stat + $HBoxContainer/card_slot5.main_stat) + (medic_total_combat_stat / 2)
		assault_squad_defence_stat = ($HBoxContainer/card_slot2.main_stat + $HBoxContainer/card_slot3.main_stat + $HBoxContainer/card_slot4.main_stat + $HBoxContainer/card_slot5.main_stat) + (medic_total_combat_stat / 2)
	else:
		assault_squad_attack_stat = $HBoxContainer/card_slot2.main_stat + $HBoxContainer/card_slot3.main_stat + $HBoxContainer/card_slot4.main_stat + $HBoxContainer/card_slot5.main_stat
		assault_squad_defence_stat = $HBoxContainer/card_slot2.main_stat + $HBoxContainer/card_slot3.main_stat + $HBoxContainer/card_slot4.main_stat + $HBoxContainer/card_slot5.main_stat

	pilot_total_piloting_stat = $HBoxContainer/card_slot.main_stat
	pilot_total_gunner_stat = $HBoxContainer/card_slot.secondary_stat
	
	update_labels()


func _on_av_1_button_pressed() -> void:
	if chosen_av != "" and chosen_av != "AV-1":
		world.avs_list[chosen_av] += 1
	chosen_av = "AV-1"
	world.avs_list[chosen_av] -= 1
	get_av_list()
	av_stats["av_maneuverability"] = 1
	av_stats["av_speed"] = 1
	av_stats["av_model"] = "AV-1"
	av_stats["av_fuel_cost"] = 2
	$AVList/AVLabel.text = "AV-1 \n\nWorker horse. Low maneuverability, low speed, low price."
	$AVList/AVOptions.visible = false
	_on_card_slot_update_stats()


func _on_av_2_button_pressed() -> void:
	if chosen_av != "" and chosen_av != "AV-2":
		world.avs_list[chosen_av] += 1
	chosen_av = "AV-2"
	world.avs_list[chosen_av] -= 1
	get_av_list()
	av_stats["av_maneuverability"] = 3
	av_stats["av_speed"] = 2
	av_stats["av_model"] = "AV-2"
	av_stats["av_fuel_cost"] = 5
	$AVList/AVLabel.text = "AV-2 \n\nA backbone of every military. Exceptional maneuverability paired with increased speed"
	$AVList/AVOptions.visible = false
	_on_card_slot_update_stats()

func _on_av_3_button_pressed() -> void:
	if chosen_av != "" and chosen_av != "AV-3":
		world.avs_list[chosen_av] += 1
	chosen_av = "AV-3"
	world.avs_list[chosen_av] -= 1
	get_av_list()
	av_stats["av_maneuverability"] = 1
	av_stats["av_speed"] = 4
	av_stats["av_model"] = "AV-3"
	av_stats["av_fuel_cost"] = 10
	$AVList/AVLabel.text = "AV-3 \n\nIt's called a rocket for a reason. Unmatched speed at a cost of low maneuverability"
	$AVList/AVOptions.visible = false
	_on_card_slot_update_stats()
