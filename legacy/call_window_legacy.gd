extends Control

var assigned_slot: Control = null
var team_slots = {
	"pilot": null,
	"assault_1": null,
	"assault_2": null,
	"assault_3": null,
	"assault_4": null,
	"medic": null,
	"assistant": null
}



var total_attack = 0
var total_defence = 0
var total_first_aid = 0
var total_piloting = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var mission_report_text = $Background/MissionReport/MarginContainer/MissionReportText
	var patient_status_text = $PatientStatus/MarginContainer/PatientStatusText
	var pilot_label = $SlotNamesLabels/PilotLabel
	var assault_label = $SlotNamesLabels/AssaultLabel
	var medic_label = $SlotNamesLabels/MedicLabel
	var assistant_label = $SlotNamesLabels/AssistantLabel


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass



func _on_close_pressed() -> void:
	queue_free()
